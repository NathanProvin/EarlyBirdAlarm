# Early Bird Alarm: iPhone / App Store, step by step

Written 2026-12-09 for the iOS port of 1.5.1. The Android twin is `production-deploy.md`. App Store Connect is shown in English; the French label is in brackets when it differs. Apple renames menu items now and then: if a label doesn't match, look for the closest one on the same page.

**Order:** sections 1 to 8 now (accounts: Apple takes 1 to 3 days to approve). Then I send the first test build (section 9). Sections 10 to 15 come once the friend's iPhone has validated the builds.

## 0. The big picture
| Item | What it is | Cost |
|---|---|---|
| Apple Developer Program | Required to publish anything on the App Store | **99 € per year** |
| Codemagic | A Mac in the cloud: it builds the iPhone app from the GitHub repo, signs it and sends it to Apple. You never need a Mac. | Free: 500 build minutes per month (about 30 builds) |
| TestFlight | Apple's beta app: your friend installs the test builds from it | Free |
| Your friend's iPhone | Must run **iOS 26 or later** (Settings → General → About → iOS Version). An iPhone 11 or newer can update for free (Settings → General → Software Update). | — |

**Why iOS 26 minimum:** only Apple's own alarm system (AlarmKit, iOS 26+) can ring when the app is closed, after a reboot, on silent. About 85–88 % of iPhones run iOS 26 or 27 today (December 2026).

**How the alarm works on iPhone (different from Android):** at the alarm time, iOS shows its own big alarm screen with the bird's song and two buttons: **Guess the bird** (opens the quiz in the app, after Face ID) and **Stop**. Stop gives no card, and the rooster backup still rings 3 minutes later unless the bird was guessed. iPhones can't show the app itself over the lock screen.

## 1. An Apple Account with two-factor authentication
You can use your existing Apple Account (the one for iCloud or the App Store), or create one at https://account.apple.com. The **legal name** on the developer account is the **seller name** shown on the App Store.
1. https://account.apple.com → sign in → **Sign-In and Security** [Connexion et sécurité] → make sure **Two-Factor Authentication** is on. Apple requires it. With no Apple device of your own, use your phone number as the trusted number: codes arrive by SMS.
2. Write down the email of this Apple Account: it's your Apple Developer login from now on.

## 2. Enroll in the Apple Developer Program (individual)
**Individual** is right for you: no company and no D-U-N-S number needed. Your name appears as the seller. "Organization" needs a registered company and a D-U-N-S number, so skip it.
1. Go to https://developer.apple.com/programs/enroll/ → **Start your enrollment** [Commencer votre inscription].
2. Sign in with the Apple Account from step 1. Accept the developer agreement.
3. Entity type: **Individual / Sole Proprietor** [Particulier / Entrepreneur individuel]. Fill in your legal name and address exactly as on your ID.
4. Pay **99 €** by card.
5. Apple may ask for an ID check: a photo of your ID card or passport, through the web or the **Apple Developer** app on an iPhone. Your friend's iPhone works for that: sign in **inside the Apple Developer app only**, then sign out.
6. Wait for the email "Welcome to the Apple Developer Program": usually **24–48 h**, sometimes a few days. Nothing below works before it arrives.

## 3. Agreements, tax and bank (needed before in-app purchases work, even in tests)
https://appstoreconnect.apple.com → **Business** [Activité]:
1. **Paid Apps Agreement** [Contrat pour les apps payantes] → **View and Agree to Terms** [Afficher et accepter les conditions].
2. **Bank account** [Compte bancaire] → add your IBAN (the account you get the money on). Currency: EUR.
3. **Tax forms** [Formulaires fiscaux]: the **W-8BEN** (you aren't a US person; France has a tax treaty with the US, article 12, royalties at 0 %). It takes 5 minutes, in English: name, address, French tax number (numéro fiscal, on your tax notice), treaty country France.
4. Status must turn **Active** [Actif]. It can take a day.
5. **Small Business Program:** apply at https://developer.apple.com/app-store/small-business-program/. Apple's commission drops from 30 % to **15 %** while you earn under 1 M$ a year. Free; accepted in a few days.

### Digital Services Act (EU): trader status
App Store Connect will ask whether you are a **trader** [Commerçant]. Selling in-app purchases (Plus, tips) means **yes**. Apple then **shows your address, phone number and email publicly** on the app's page in the EU (same rule as Google Play's developer address).
- Use a contact email you're fine making public (the app's contact address).
- The address can be a postal address that reaches you (a business domiciliation or a PO box works if you don't want your home address shown). Decide this before you fill the form: Apple verifies the phone and email by code.

## 4. The app's identity (Certificates, Identifiers & Profiles)
https://developer.apple.com/account → **Certificates, IDs & Profiles** [Certificats, identifiants et profils]:
1. **Identifiers** [Identifiants] → **+** → **App IDs** → **App** → Continue.
   - Description: `Early Bird`
   - Bundle ID: **Explicit** → `com.nathanprovin.earlybird` (the same as on Android)
   - Capabilities: tick **Sign In with Apple** (leave "Enable as a primary App ID" selected). In-App Purchase is on by default.
   - Continue → Register.
2. **Keys** [Clés] → **+** → name `Early Bird Sign in with Apple` → tick **Sign In with Apple** → **Configure** → primary App ID `com.nathanprovin.earlybird` → Save → Continue → Register → **Download** the `.p8` file (**only once**: keep it safe, not in the repo). Note its **Key ID** (10 characters). Firebase needs it in step 6 so that deleting an account also revokes the Apple sign-in, which Apple requires.
3. Your **Team ID**: top right of https://developer.apple.com/account → **Membership details** [Détails de l'adhésion] (10 characters). Note it.

You don't create certificates or provisioning profiles: Codemagic makes them for you (step 7).

## 5. App Store Connect: the app and the build robot's key
### 5.1 Create the app
https://appstoreconnect.apple.com → **Apps** → **+** → **New App** [Nouvelle app]:
- Platforms: **iOS**
- Name: `Early Bird: Bird Song Alarm` (30 characters max; unique on the whole App Store. If it's taken, try `Early Bird – Bird Song Alarm`)
- Primary language: **French** or **English (U.K.)**. It's the fallback language for countries without their own text. English reaches more stores; French is fine too, since the other languages are added anyway.
- Bundle ID: pick `com.nathanprovin.earlybird` (from step 4)
- SKU: `earlybird` (internal, never shown)
- User access: Full Access
- Create. Note the **Apple ID** of the app (a number, in **App Information** [Informations sur l'app]): the App Store link is `https://apps.apple.com/app/id<that number>`. **Send it to me**: the invite page needs it.

### 5.2 An API key for Codemagic
**Users and Access** [Utilisateurs et accès] → **Integrations** [Intégrations] → **App Store Connect API** → **Team Keys** [Clés d'équipe] → **+**:
- Name: `Codemagic`, Access: **App Manager** [Gestionnaire d'apps]
- Generate → note the **Issuer ID** (top of the page) and the **Key ID** → **Download API Key** (`AuthKey_XXXX.p8`, **downloadable once**; keep it next to the other one, not in the repo).

## 6. Firebase: add the iPhone app
https://console.firebase.google.com → project **earlybird-alarm**:
1. **Project settings** (⚙) → **Your apps** → **Add app** → **iOS** (Apple icon).
   - Bundle ID: `com.nathanprovin.earlybird`, nickname `Early Bird iOS`, App Store ID: the number from 5.1 (optional, can be added later)
   - **Register app** → **Download GoogleService-Info.plist** → skip the other steps (I do them in code).
2. **Authentication** → **Sign-in method**:
   - **Google**: already on. Open it, Save again (this makes sure the iOS client exists). Then download `GoogleService-Info.plist` **again** from Project settings: the second copy contains `CLIENT_ID` and `REVERSED_CLIENT_ID`.
   - **Add new provider** → **Apple** → Enable. Under **OAuth code flow configuration**: Apple Team ID (step 4.3), Key ID and the `.p8` content (step 4.2; open the file in Notepad and paste all of it). Leave Services ID empty (only needed for the web). Save.
3. **Send me these 6 values** from `GoogleService-Info.plist` (open it in Notepad): `API_KEY`, `GCM_SENDER_ID`, `GOOGLE_APP_ID`, `CLIENT_ID`, `REVERSED_CLIENT_ID`, `STORAGE_BUCKET`. They aren't secrets (they're in every installed app), but keep the file out of chats you don't control.
4. **API key restriction** (as done for Android): https://console.cloud.google.com → project earlybird-alarm → **APIs & Services** → **Credentials** → the key named **iOS key (auto created by Firebase)** → **Application restrictions: iOS apps** → add `com.nathanprovin.earlybird` → Save. Don't touch the Android key.

Nothing to change in Firestore: the rules are the same for both phones, and an Android player who moves to iPhone gets the collection back by signing in with the same Google or email account.

## 7. Codemagic: the Mac in the cloud
1. https://codemagic.io/signup → **Sign up with GitHub** → authorize Codemagic for the repository **NathanProvin/EarlyBirdAlarm** (only this one is enough).
2. **Add application** → GitHub → EarlyBirdAlarm → project type **Flutter App (via codemagic.yaml)**. The `codemagic.yaml` at the repo root is already written.
3. **Team settings** (or your personal account settings) → **Integrations** → **Developer Portal** → **Connect** → name it **`Early Bird ASC`** (exactly: `codemagic.yaml` uses that name) → paste the Issuer ID, Key ID and upload the `AuthKey_XXXX.p8` (step 5.2).
4. Code signing, once (no Mac needed, everything in the browser):
   1. Codemagic → **Team settings** (or Personal account settings) → **codemagic.yaml settings** → **Code signing identities** → **iOS certificates** → **Generate certificate** → type **Apple Distribution**, reference name `earlybird_distribution`, the key `Early Bird ASC` → Generate. Codemagic keeps its private key: nothing to download.
   2. https://developer.apple.com/account → **Profiles** [Profils] → **+** → **App Store Connect** (under Distribution) → App ID `com.nathanprovin.earlybird` → the certificate Codemagic just made (Apple Distribution, today's date) → name `Early Bird App Store` → Generate. No need to download it.
   3. Back in Codemagic → Code signing identities → **iOS provisioning profiles** → **Fetch profiles** → tick `Early Bird App Store` → reference name `earlybird_app_store` → Download selected.
   - If you add a capability to the App ID later (step 4.1), the profile becomes "Invalid": open it in the Apple portal → Edit → Save, then Fetch it again in Codemagic.
4b. **Firebase config (once):** `app/lib/firebase_options.dart` stays off the public repo. The app in Codemagic → **Environment variables** → Add: name `FIREBASE_OPTIONS`, value = the file's base64 (I prepare it), group `firebase`, **Secure** ticked → Add. If the Firebase values change, replace it.
5. To build: the app in Codemagic → **Start new build** → branch `main` → workflow **iOS TestFlight** → Start. It takes 15–25 minutes. When green, the build appears in App Store Connect → the app → **TestFlight** after another 10–30 minutes ("Processing").
6. **A red build**: open the failed step, scroll to the first red line, copy the 30 lines around it and send them to me. I fix, push, you start again.

### 7b. App Preview: the iPhone simulator in the browser (optional)
For UI checks and the 6.9" store screenshots, not the alarm (AlarmKit, lock screen, reboot, Face ID, purchases: only a real iPhone). Paid per minute after the trial (100 min, then $0.095/min, 20 min max per session); needs a Codemagic **team** on Pay as you go. Workflow **iOS simulator preview** (unsigned, ~10 min) → the build page → Artifacts → **Quick Launch** next to `Runner.app`. Device: ⋯ → Change device. Always **Stop session** when done.

Free minutes: about 30 builds a month, enough. Watch the counter in Codemagic → Billing; it resets on the 1st.

## 8. TestFlight: your friend's iPhone
### 8.1 Once
1. Your friend's iPhone: **iOS 26 or later** (see 0).
2. App Store Connect → **Users and Access** [Utilisateurs et accès] → **+** → your friend's first name, last name, and the **email of the Apple Account used on that iPhone** → role **Marketing** (it sees nothing sensitive) → Invite. Your friend accepts the email invitation (it creates nothing on their phone).
3. The app → **TestFlight** → **Internal Testing** [Tests internes] → **+** → group `Friends` → add your friend (and yourself). Tick **Enable automatic distribution** [Distribution automatique]: every new build reaches them without you doing anything.
4. On the iPhone: install **TestFlight** from the App Store → open the invitation email on the iPhone (or the code in TestFlight) → **Install**. The beta app has an orange dot next to its name.

Internal testers get each build as soon as Apple has processed it: no review. (The other way, "External testing" with a public link, needs a short Apple review per version; use it later for more testers.)

### 8.2 Each test build
- Purchases in TestFlight builds are **free** (sandbox): buy anything, nothing is charged. A "Sandbox" dialog may ask for the Apple Account password.
- **Feedback:** take a screenshot in the app → TestFlight offers "Share Beta Feedback" → write what's wrong. It reaches App Store Connect → TestFlight → **Feedback**, with the iPhone model and iOS version. A crash shows a "Share" prompt: accept it. Crashes are in TestFlight → **Crashes** [Plantages].
- I send a short test list with each build. The first one (the alarm check) is the important one:
  1. Open the app, onboarding, region, a Training quiz, sign in with Google: the collection comes back.
  2. **Alarm, phone locked, app swiped away** (swipe up from the bottom, hold, throw the app up): an alarm 2 minutes ahead. It must ring with a **bird song** (not a generic tone) for long enough. Tap **Guess the bird** → Face ID → the quiz of the right bird.
  3. Again, but tap **Stop**: the rooster must ring 3 minutes later.
  4. Snooze from the quiz: rings again after the snooze time.
  5. An alarm repeating every day: let it ring tomorrow without opening the app in between.
  6. Turn the iPhone off and on with an alarm set: it still rings.

## 9. What I build meanwhile (nothing to do on your side)
- The `ios/` part of the app (the same Flutter code; only the iPhone shell is new), Apple's alarm system, Sign in with Apple, a **Restore purchases** button (Apple requires it), App Store texts instead of Google Play ones, the invite page that sends each friend to the right store, the iPhone icon.
- On Android nothing changes: every iPhone difference is behind an "is this an iPhone" test.

---
Sections 10 to 15 come after the TestFlight builds are validated.

## 10. In-app purchases (App Store Connect → the app → Monetization [Monétisation])
Create the **same ids** as on Play. The code reads them from Apple automatically.

| Product ID | Type in App Store Connect | Reference name | Price |
|---|---|---|---|
| `tip_espresso` | **Consumable** [Consommable] | Tip espresso | 0,99 € |
| `tip_cappuccino` | Consumable | Tip cappuccino | 1,99 € |
| `tip_breakfast` | Consumable | Tip breakfast | 4,99 € |
| `tip_binoculars` | Consumable | Tip binoculars | 19,99 € |
| `twitch_plus` | **Non-Consumable** [Non consommable] | Early Bird Plus Eagle (for life) | 4,99 € |
| `plus_pigeon` | **Non-Renewing Subscription** [Abonnement non renouvelable] | Early Bird Plus Pigeon (1 month) | 0,99 € |
| `plus_duck` | Non-Renewing Subscription | Early Bird Plus Duck (6 months) | 2,99 € |

`plus_month` / `plus_year` were deleted in App Store Connect on 2026-12-18 and Apple never reuses a product id: the iPhone passes are `plus_pigeon` / `plus_duck` (`purchases.dart`); Android keeps `plus_month` / `plus_year`.

The two passes are **non-renewing subscriptions**, not consumables: Apple wants time-limited access sold that way. They never renew; the app adds their days, as on Android.

For each product:
1. **In-App Purchases** [Achats intégrés] (or **Subscriptions** → *Non-Renewing* for the two passes) → **+** → type, reference name, product ID → Create.
2. **Availability** [Disponibilité]: all countries.
3. **Price Schedule** [Calendrier des prix] → base country **France** → the price; Apple fills in the other currencies.
4. **App Store Localization** [Localisation] → **+** for each language: display name and description, from `store-listing.md` → "App Store — in-app purchases" (French first, then English, German, Spanish).
5. **Review Information** [Informations pour la vérification]: a screenshot of the Plus sheet (or the tips screen) from the TestFlight build, and a note: "Tip: thanks the developer, unlocks nothing" / "Unlocks Early Bird Plus (unlimited boosters, Species Radar, card crafting) for 30 days / 6 months / for life".
6. Status must reach **Ready to Submit** [Prêt à être soumis].

**Important:** the first version must be submitted **with** its in-app purchases (step 12.4: since July 2026 they join the same draft submission as the version, through **Add for Review**). Otherwise App Review rejects with "2.1: we couldn't find the in-app purchases".

## 11. App information
The app → **App Information** [Informations sur l'app]:
- Subtitle (30): from `store-listing.md` → "App Store".
- Category: **Lifestyle** [Style de vie] primary, **Games → Card** [Jeux → Cartes] secondary. Or Utilities: the alarm is the entry point.
- Content rights: "No, it does not contain, show or access third-party content" is wrong here: tick that the app **uses third-party content** and that you **have the rights** (CC licences, credited in the app).
- **Age Rating** [Classification par âge] → Edit: answer as in `store-listing.md` → "App Store — age rating" (no violence, no gambling; user-generated content: **yes**, the @names and avatars, with report and block in the app). Expected result: 9+ or 13+.
- Privacy Policy URL: `https://cdn.earlybirdalarm.app/privacy.html`
- Before submitting, I publish the new pages (`get.html` with the App Store id, `support.html`, the privacy pages' iPhone section) with `py pipeline/build.py publish` (copy only, nothing deleted).
- **App Privacy** [Confidentialité de l'app] → Get Started: answers in `store-listing.md` → "App Store — App Privacy" (email and name for the account, user ID, gameplay content for the cloud backup; not used for tracking; coarse location stays on the phone, not collected).
- **Pricing and Availability** [Prix et disponibilité]: Free; countries: all, or at least those the catalog covers (Europe, North America, Mexico and Central America, North Africa and the Middle East, Australia, New Zealand).

## 12. The version page and the submission
The app → **iOS App** → **1.5.1 Prepare for Submission** [Préparer pour la soumission]:
1. **Screenshots**: the **6.9" display** slot (1290 × 2796). Use the iPhone screenshots I prepare from your friend's phone (`store/ios-screenshots/`, 3 to 10 images). Apple scales them down for smaller iPhones. iPad: none (the app is iPhone-only).
2. Promotional text, description, keywords, support URL (`https://cdn.earlybirdalarm.app/support.html`), marketing URL (optional): from `store-listing.md` → "App Store", for each language. **Copyright** (required, same page, General section): `2026 Nathan Provin`. Header and Search Results (optional, iOS 27+): `store/ios-header.png` and `store/ios-search.png` (`py pipeline/store_assets.py`). Add languages with the language menu at the top right of the page.
3. **Build** → **+** → pick the TestFlight build validated by your friend. Export compliance is already answered in the app ("no non-exempt encryption").
4. **In-App Purchases** (no longer on the version page since July 2026): sidebar → **Monetization** → **In-App Purchases** → **Edit** → tick the 4 tips and the Eagle → **Add for Review** → choose iOS and this version. Then **Subscriptions** → at the bottom, **Non-Renewing Subscriptions** → **Manage** → the same with the 2 passes (no subscription group: groups are for auto-renewable ones; ignore the rest of that page). All 7 and the version must sit in the **same draft submission** before **Submit for Review** (step 7). A product shows in the list only once it is **Ready to Submit** (step 10.6).
5. **App Review Information** [Informations pour la vérification de l'app]:
   - Sign-in required: **yes**, with a demo account: an email + password account I create, with one friend and a few cards, so the reviewer can see trades and duels.
   - Notes: from `store-listing.md` → "App Store — review notes" (how to test an alarm in 2 minutes, AlarmKit, where Plus and the purchases are, Restore purchases).
   - Contact: your name, phone, email (only Apple sees it).
6. **Version Release** [Publication de la version]: **Manually release this version** [Publier manuellement cette version] (you choose the day).
7. **Add for Review** [Ajouter pour vérification] → **Submit for Review** [Soumettre pour vérification].

Review usually takes **24–48 h**. You get an email for each status. The answers to common rejections:
| Rejection | What it means | Answer |
|---|---|---|
| 2.1 Information needed / IAP not found | The products weren't attached, or the reviewer didn't find them | Attach them (12.4); reply with where Plus is (Training tab → "⚡ Early Bird Plus" under the boosters) |
| 4.8 Login services | They want Sign in with Apple | It's on the account page (person icon) on iPhone: reply with a screenshot |
| 5.1.1(v) Account deletion | They want deletion in the app | Profile → Account management → Delete account; reply with the path |
| 2.3.10 Other platforms | A mention of Android or Google Play in the app or screenshots | Send it to me (it should not happen: the iPhone build uses App Store wording) |
| 2.5.4 Background modes | Background audio | The iPhone build uses none (AlarmKit rings the alarm); reply so |
| 4.2 / 4.3 | Rare for this app | Send it to me |
Reply in **App Store Connect → the app → App Review** [Vérification de l'app] (the "Resolution Center"), politely, with a screenshot. Then resubmit.

## 13. Release
1. Status **Pending Developer Release** [En attente de publication par le développeur] → **Release This Version** [Publier cette version].
2. **Phased release** [Publication progressive] (for updates only): Apple spreads automatic updates over 7 days; new downloads get it at once. Turn it on for updates.
3. The App Store link: `https://apps.apple.com/app/id<the app's Apple ID>`. The in-app invite link already sends iPhones there.
4. Day 1–3: App Store Connect → **App Analytics** and **TestFlight → Crashes**; Xcode Organizer isn't needed (Codemagic has no Mac for you, and App Store Connect shows the crash count). Firebase → Firestore → Usage stays far under the free quota.

## 14. Next versions (both phones from the same code)
1. I bump `app/pubspec.yaml` `version: x.y.z+N`; Android builds the bundle as before (`production-deploy.md`).
2. iPhone: Codemagic → Start new build. The build number is Codemagic's own counter: always higher, nothing to manage.
3. App Store Connect → the app → **+** next to "iOS App" → the new version number → What's New (from `store-listing.md`, the same notes as on Play, max 4000 characters) → pick the build → Submit. Updates are usually reviewed within a day.
4. Catalog changes (photos, recordings, series) never need an app release, on either phone.

## 15. Troubleshooting
| Problem | Fix |
|---|---|
| Codemagic: "No matching profiles found" / "Sign in with Apple capability" | The App ID lacks Sign In with Apple: step 4.1, tick it, Save, rebuild |
| Codemagic: "Maximum number of certificates" | Step 7.4 |
| Upload: "bundle version must be higher" | Start a new build (Codemagic's number goes up by itself) |
| Products don't load in TestFlight (Plus sheet says purchases unavailable) | The Paid Apps agreement isn't Active yet (step 3), or a product isn't "Ready to Submit"; wait up to an hour after creating products |
| "Something went wrong" on sign-in / cloud | The iOS API key restriction or the Firebase values: step 6.3 and 6.4 |
| Google sign-in opens and closes at once | `REVERSED_CLIENT_ID` not in the build yet: send me the plist values (step 6.3) |
| The alarm rings with a generic tone, not the bird | Tell me: the known fallback (the bird plays after "Guess the bird") is ready |
| TestFlight build "Missing Compliance" | Shouldn't happen (the app declares it); answer "None of the algorithms mentioned above" |
