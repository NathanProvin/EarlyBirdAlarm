import ActivityKit
import AlarmKit
import AppIntents
import AudioToolbox
import AVFoundation
import Flutter
import Network
import SwiftUI
import UIKit
import UserNotifications
import alarm

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // The alarm plugin submits its refresh task whenever it holds an alarm (the in-app ring
    // after "Guess the bird"): iOS kills the app if the handler wasn't registered at launch.
    SwiftAlarmPlugin.registerBackgroundTasks()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "EarlyBird") {
      EarlyBird.shared.register(registrar)
    }
  }
}

/// The app's own channels (MainActivity.kt on Android) with their iPhone meaning, and
/// AlarmKit (iOS 26+), which rings the alarms even when the app is closed (ios_alarms.dart).
final class EarlyBird: NSObject {
  static let shared = EarlyBird()

  private var registrar: FlutterPluginRegistrar?
  private var kit: FlutterMethodChannel?
  private let network = NWPathMonitor()
  private var buzzTimer: Timer?

  func register(_ registrar: FlutterPluginRegistrar) {
    self.registrar = registrar
    network.start(queue: .main)
    let messenger = registrar.messenger()
    func on(_ name: String, _ handler: @escaping FlutterMethodCallHandler) {
      FlutterMethodChannel(name: "early_bird/\(name)", binaryMessenger: messenger)
        .setMethodCallHandler(handler)
    }
    on("version") { _, result in
      result(Bundle.main.infoDictionary?["CFBundleShortVersionString"])
    }
    on("network") { [weak self] _, result in
      result(self?.network.currentPath.isExpensive ?? false)  // mobile data or hotspot
    }
    on("referrer") { _, result in result(nil) }  // the App Store has no install referrer
    on("lock_screen") { _, result in result(nil) }  // an app can't show over the lock screen
    on("invites") { _, result in result(nil) }  // no background checks: popups in the app
    on("buzz") { [weak self] call, result in
      self?.buzz(call.method == "start")
      result(nil)
    }
    on("wake") { [weak self] call, result in self?.wake(call, result) }
    on("reminders") { call, result in
      Reminders.schedule(call.arguments as? String)
      result(nil)
    }
    let kit = FlutterMethodChannel(name: "early_bird/alarmkit", binaryMessenger: messenger)
    kit.setMethodCallHandler { [weak self] call, result in self?.alarmKit(call, result) }
    self.kit = kit
    NotificationCenter.default.addObserver(
      forName: GuessIntent.tapped, object: nil, queue: .main
    ) { [weak self] _ in
      self?.kit?.invokeMethod("opened", arguments: nil)
    }
  }

  /// RingScreen's vibration (only while the app is open): one buzz a second.
  private func buzz(_ on: Bool) {
    buzzTimer?.invalidate()
    buzzTimer = nil
    guard on else { return }
    buzzTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
      AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
    }
  }

  /// The onboarding's alarm rows: "fullScreen" is AlarmKit's permission on iOS; battery
  /// is never a problem.
  private func wake(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    switch call.method {
    case "fullScreen":
      Task { @MainActor in result(AlarmManager.shared.authorizationState == .authorized) }
    case "fixFullScreen":
      Task { @MainActor in
        if AlarmManager.shared.authorizationState == .notDetermined {
          _ = try? await AlarmManager.shared.requestAuthorization()
        } else if let url = URL(string: UIApplication.openSettingsURLString) {
          await UIApplication.shared.open(url)
        }
        result(nil)
      }
    default:
      result(true)
    }
  }

  private func alarmKit(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    switch call.method {
    case "schedule":
      guard let args = call.arguments as? [String: Any] else { return result(nil) }
      Task { @MainActor in
        do {
          try await self.schedule(args)
          result(nil)
        } catch {
          result(FlutterError(code: "alarmkit", message: "\(error)", details: nil))
        }
      }
    case "cancel":
      guard let id = call.arguments as? Int, id >= 0 else { return result(nil) }
      Task { @MainActor in
        try? AlarmManager.shared.cancel(id: Self.uuid(id))
        result(nil)
      }
    case "opened":
      let defaults = UserDefaults.standard
      result(defaults.object(forKey: GuessIntent.key))
      defaults.removeObject(forKey: GuessIntent.key)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  @MainActor private func schedule(_ args: [String: Any]) async throws {
    let manager = AlarmManager.shared
    if manager.authorizationState == .notDetermined {
      _ = try await manager.requestAuthorization()
    }
    let id = args["id"] as? Int ?? 0
    try? manager.cancel(id: Self.uuid(id))
    let days = (args["weekdays"] as? [String] ?? []).compactMap { Self.weekdays[$0] }
    let schedule: Alarm.Schedule
    if days.isEmpty {
      let ms = (args["at"] as? NSNumber)?.doubleValue ?? 0
      schedule = .fixed(Date(timeIntervalSince1970: ms / 1000))
    } else {
      let time = Alarm.Schedule.Relative.Time(
        hour: args["hour"] as? Int ?? 7, minute: args["minute"] as? Int ?? 0)
      schedule = .relative(Alarm.Schedule.Relative(time: time, repeats: .weekly(days)))
    }
    let alert = AlarmPresentation.Alert(
      title: LocalizedStringResource(stringLiteral: args["title"] as? String ?? "Early Bird"),
      stopButton: AlarmButton(
        text: LocalizedStringResource(stringLiteral: Self.stopLabel),
        textColor: .white, systemImageName: "stop.fill"),
      secondaryButton: AlarmButton(
        text: LocalizedStringResource(stringLiteral: args["guess"] as? String ?? "Guess the bird!"),
        textColor: .white, systemImageName: "bird.fill"),
      secondaryButtonBehavior: .custom)
    let attributes = AlarmAttributes<BirdAlarm>(
      presentation: AlarmPresentation(alert: alert), metadata: BirdAlarm(),
      tintColor: Color(red: 0.91, green: 0.64, blue: 0.24))  // Blackbird's accent
    var sound = AlertConfiguration.AlertSound.default
    if let name = try? self.sound(args["sound"] as? String, id: id) { sound = .named(name) }
    _ = try await manager.schedule(
      id: Self.uuid(id),
      configuration: AlarmManager.AlarmConfiguration<BirdAlarm>(
        schedule: schedule, attributes: attributes,
        secondaryIntent: GuessIntent(alarm: id), sound: sound))
  }

  /// AlarmKit plays its sound from Library/Sounds: the clip (AAC, 5–30 s) converted to PCM
  /// and repeated to 29 s, as it may be played once and over 30 s falls back to the default.
  /// A new name each time, in case the system caches sounds by name.
  private func sound(_ source: String?, id: Int) throws -> String? {
    guard let source else { return nil }
    var path = source
    if source.hasPrefix("assets/") {
      guard let key = registrar?.lookupKey(forAsset: source),
        let bundled = Bundle.main.path(forResource: key, ofType: nil)
      else { return nil }
      path = bundled
    }
    let files = FileManager.default
    let dir = files.urls(for: .libraryDirectory, in: .userDomainMask)[0]
      .appendingPathComponent("Sounds")
    try files.createDirectory(at: dir, withIntermediateDirectories: true)
    for old in (try? files.contentsOfDirectory(atPath: dir.path)) ?? []
    where old.hasPrefix("eb_\(id)_") {
      try? files.removeItem(at: dir.appendingPathComponent(old))
    }
    let input = try AVAudioFile(forReading: URL(fileURLWithPath: path))
    let format = input.processingFormat
    guard
      let buffer = AVAudioPCMBuffer(
        pcmFormat: format, frameCapacity: AVAudioFrameCount(input.length))
    else { return nil }
    try input.read(into: buffer)
    let clip = buffer.frameLength
    guard clip > 0 else { return nil }
    let name = "eb_\(id)_\(Int(Date().timeIntervalSince1970)).caf"
    let output = try AVAudioFile(
      forWriting: dir.appendingPathComponent(name),
      settings: [
        AVFormatIDKey: kAudioFormatLinearPCM, AVSampleRateKey: format.sampleRate,
        AVNumberOfChannelsKey: format.channelCount, AVLinearPCMBitDepthKey: 16,
        AVLinearPCMIsFloatKey: false,
      ],
      commonFormat: format.commonFormat, interleaved: format.isInterleaved)
    var left = AVAudioFrameCount(29 * format.sampleRate)
    while left > 0 {
      buffer.frameLength = min(clip, left)
      try output.write(from: buffer)
      left -= buffer.frameLength
    }
    return name
  }

  /// A stable AlarmKit id for the app's alarm id (backup ids included).
  static func uuid(_ id: Int) -> UUID {
    let digits = String(id)
    return UUID(
      uuidString: "EB000000-0000-4000-8000-"
        + String(repeating: "0", count: max(0, 12 - digits.count)) + digits)!
  }

  static let weekdays: [String: Locale.Weekday] = [
    "monday": .monday, "tuesday": .tuesday, "wednesday": .wednesday, "thursday": .thursday,
    "friday": .friday, "saturday": .saturday, "sunday": .sunday,
  ]

  /// The alert's Stop button in the phone's language (the app's 4 languages).
  static var stopLabel: String {
    let lang = Locale.preferredLanguages.first.map { String($0.prefix(2)) } ?? "en"
    return ["fr": "Arrêter", "de": "Stopp", "es": "Detener"][lang] ?? "Stop"
  }
}

struct BirdAlarm: AlarmMetadata {}

/// "Guess the bird" on the alarm alert: opens the app, which rings that alarm in the app
/// and shows its quiz (ios_alarms.dart kitOpened).
struct GuessIntent: LiveActivityIntent {
  static let key = "eb_opened"
  static let tapped = Notification.Name("eb_opened")
  static let title: LocalizedStringResource = "Guess the bird"
  static let openAppWhenRun = true

  @Parameter(title: "Alarm") var alarm: Int

  init() {}
  init(alarm: Int) { self.alarm = alarm }

  func perform() async throws -> some IntentResult {
    UserDefaults.standard.set(alarm, forKey: Self.key)
    await MainActor.run { NotificationCenter.default.post(name: Self.tapped, object: nil) }
    return .result()
  }
}

/// Come-back reminders (reminders.dart; Reminders.kt on Android): Dart sends
/// [{at, title, body, channel}] each time the app goes to the background, nothing to cancel.
enum Reminders {
  static let max = 4

  static func schedule(_ json: String?) {
    let center = UNUserNotificationCenter.current()
    center.removePendingNotificationRequests(
      withIdentifiers: (0..<max).map { "eb_reminder_\($0)" })
    guard let data = json?.data(using: .utf8),
      let list = (try? JSONSerialization.jsonObject(with: data)) as? [[String: Any]]
    else { return }
    let now = Date().timeIntervalSince1970 * 1000
    for (i, r) in list.prefix(max).enumerated() {
      guard let at = (r["at"] as? NSNumber)?.doubleValue, at > now else { continue }
      let content = UNMutableNotificationContent()
      content.title = r["title"] as? String ?? ""
      content.body = r["body"] as? String ?? ""
      content.sound = .default
      let when = Calendar.current.dateComponents(
        [.year, .month, .day, .hour, .minute, .second],
        from: Date(timeIntervalSince1970: at / 1000))
      center.add(
        UNNotificationRequest(
          identifier: "eb_reminder_\(i)", content: content,
          trigger: UNCalendarNotificationTrigger(dateMatching: when, repeats: false)))
    }
  }
}
