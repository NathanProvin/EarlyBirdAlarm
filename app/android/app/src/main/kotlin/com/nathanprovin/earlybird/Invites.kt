package com.nathanprovin.earlybird

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray

/// Trades and challenges received while the app is away (invites.dart): every 30 min,
/// an inexact alarm that doesn't wake the phone (checks while it sleeps would cost
/// battery for nothing) starts a headless Flutter engine on main.dart's inviteCheck,
/// which reads Firestore and returns the notifications to post. Checks stop a week
/// after the app was last left.
/// shortcut: 4 Firestore reads per check per player with a friend (Spark: 50k reads a
/// day); move to FCM pushes from Cloud Functions (Blaze) if players with friends pass ~1k.
object Invites {
    private const val PREFS = "invites"
    private const val CODE = 7200
    private val every = AlarmManager.INTERVAL_HALF_HOUR
    private const val WEEK = 7 * 24 * 3600 * 1000L

    fun arm(context: Context) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putLong("armed", System.currentTimeMillis()).apply()
        context.getSystemService(AlarmManager::class.java).setInexactRepeating(
            AlarmManager.ELAPSED_REALTIME, SystemClock.elapsedRealtime() + every, every,
            pending(context),
        )
    }

    fun cancel(context: Context) {
        context.getSystemService(AlarmManager::class.java).cancel(pending(context))
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().remove("armed").apply()
    }

    /// After a reboot: armed again if it was, within its week.
    fun rearm(context: Context) {
        val armed = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getLong("armed", 0)
        if (armed > 0 && System.currentTimeMillis() - armed < WEEK) {
            context.getSystemService(AlarmManager::class.java).setInexactRepeating(
                AlarmManager.ELAPSED_REALTIME, SystemClock.elapsedRealtime() + every, every,
                pending(context),
            )
        }
    }

    fun expired(context: Context): Boolean {
        val armed = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getLong("armed", 0)
        return armed == 0L || System.currentTimeMillis() - armed > WEEK
    }

    private fun pending(context: Context) = PendingIntent.getBroadcast(
        context, CODE, Intent(context, InviteReceiver::class.java),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    fun notify(context: Context, json: String) {
        val list = JSONArray(json)
        if (list.length() == 0) return
        val manager = context.getSystemService(NotificationManager::class.java)
        for (i in 0 until list.length()) {
            val n = list.getJSONObject(i)
            val builder = if (Build.VERSION.SDK_INT >= 26) {
                manager.createNotificationChannel(
                    NotificationChannel(
                        "friends", n.optString("channel", "Friends"),
                        NotificationManager.IMPORTANCE_HIGH,
                    )
                )
                Notification.Builder(context, "friends")
            } else {
                @Suppress("DEPRECATION") Notification.Builder(context)
            }
            val open = PendingIntent.getActivity(
                context, 0,
                Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                PendingIntent.FLAG_IMMUTABLE,
            )
            manager.notify(
                n.getInt("id"),
                builder
                    .setSmallIcon(R.drawable.ic_notification)
                    .setContentTitle(n.getString("title"))
                    .setContentIntent(open)
                    .setAutoCancel(true)
                    .build(),
            )
        }
    }
}

class InviteReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val app = context.applicationContext
        if (Invites.expired(app)) return Invites.cancel(app)
        if (MainActivity.visible) return // the app pops them up itself
        val pending = goAsync()
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(app)
        loader.ensureInitializationComplete(app, null)
        val engine = FlutterEngine(app)
        val main = Handler(Looper.getMainLooper())
        var finished = false
        fun finish() {
            if (finished) return
            finished = true
            engine.destroy()
            pending.finish()
        }
        MethodChannel(engine.dartExecutor.binaryMessenger, "early_bird/invites_bg")
            .setMethodCallHandler { call, result ->
                if (call.method == "done") {
                    try {
                        (call.arguments as String?)?.let { Invites.notify(app, it) }
                    } catch (e: Exception) {
                        // A malformed list: nothing posted, the next check tries again.
                    }
                    result.success(null)
                    main.post { finish() }
                } else {
                    result.notImplemented()
                }
            }
        main.postDelayed({ finish() }, 25_000) // offline or stuck: give up until the next
        engine.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint(loader.findAppBundlePath(), "inviteCheck"),
        )
    }
}
