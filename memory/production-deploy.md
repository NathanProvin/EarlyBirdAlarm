# Early Bird Alarm: production deploy, step by step (1.4.1+10)

> **1.5.1+12 (2026-12-09), replaces 1.5.0 (never uploaded)**: the same steps with `app-release.aab` 1.5.1+12 (version code 12), release name `1.5.1 (12)`, notes from `store-listing.md` → "What's new — 1.5.1+12". No new Firestore rules, no new data type (the Card stealer count goes in the existing cloud backup).

> **1.5.0+11 (2026-12-05)**: the same steps with `app-release.aab` 1.5.0+11 (version code 11), release name `1.5.0 (11)`, notes from `store-listing.md` → "What's new — 1.5.0+11". Firestore rules for challenges and the Species ranking are already deployed. Data safety unchanged: the new notifications are local (a background check of the player's own trades and challenges), no new data type. Screenshots: still 1.4.1's (no duel or Species board shown yet).

Written 2026-11-28. Play Console is in French on the user's account: the French label is given in brackets.

## 0. What you need in hand
| Item | Where |
|---|---|
| Signed bundle 1.4.1+10 | `app/build/app/outputs/bundle/release/app-release.aab` (upload key; Play re-signs it) |
| Release notes, 4 languages | `memory/store-listing.md` → "What's new — 1.4.1+10" |
| Store texts (title, short and full description) | `memory/store-listing.md` (unchanged since 1.2, still accurate) |
| Screenshots | `store/screenshots/` (refreshed for 1.4.1) |
| Feature graphic, icon | `store/feature-graphic.png`, `store/icon-512.png` |

Already done, nothing to redo: Firestore rules (all-time board deployed 2026-11-27), catalog published on R2 (personal photos and cleanup of 2026-11-28), Plus products `plus_month` 0.99 €, `plus_year` (6 months) 2.99 €, `twitch_plus` 4.99 € active with a backwards-compatible purchase option.

## 1. Check that production is open to you
Personal developer accounts created after November 2023 must first run a **closed test with at least 12 testers opted in for 14 days in a row**.
1. Play Console → your app → **Dashboard** [Tableau de bord].
2. Look for the card **"Apply for production"** [Demander l'accès à la production].
   - Greyed out with a counter ("x / 14 days", "x / 12 testers"): keep the closed test running and come back when both are met. Step 2 still applies: put 1.4.1 on the closed track meanwhile.
   - Clickable: answer Google's questionnaire (how you recruited testers, what feedback changed, why the app is ready). Short, honest answers: friends and birders recruited by message, feedback led to the lock-screen fix, gentler ring, region picker, Training, Collection views, easier achievements. Review takes **up to 7 days**.
   - Already gone (production already granted): go straight to step 3.

## 2. Put 1.4.1+10 on the closed track (testers first)
1. **Test and release** [Tester et publier] → **Testing** [Tests] → **Closed testing** [Test fermé] → your track → **Create new release** [Créer une release].
2. **App bundles** → **Upload** [Importer] → pick `app-release.aab`. Play checks it: version code 10 must be higher than anything uploaded before (9 for 1.4.0, if it was uploaded).
3. **Release name**: `1.4.1 (10)` (pre-filled).
4. **Release notes** [Notes de version]: paste each language from `store-listing.md` between its tags:
   ```
   <en-US>
   New in 1.4
   …
   </en-US>
   <fr-FR>
   …
   </fr-FR>
   <de-DE>
   …
   </de-DE>
   <es-ES>
   …
   </es-ES>
   ```
5. **Next** [Suivant] → read the warnings (a warning about deobfuscation or native debug symbols is normal and harmless; an **error** blocks: send it to me) → **Save** [Enregistrer] → **Send for review** [Envoyer pour examen] (from **Publishing overview** [Vue d'ensemble de la publication] if it asks).
6. Updates on a test track are usually reviewed within hours. Testers get the update from Play.
7. **On the S22**: uninstall the sideloaded build only if you want to test the Play one (your collection is safe in the cloud when signed in with Google: check the ☁ ✓ on the profile first).

## 3. Update the store listing
**Grow users** [Accroître le nombre d'utilisateurs] → **Store presence** [Présence sur le Play Store] → **Main store listing** [Fiche principale du Play Store]:
1. **Phone screenshots**: delete the old ones, upload `store/screenshots/1-*.png` … in the numbered order (2 to 8 images, 1080 × 2340 is accepted).
2. If you translated listings: each language [Traductions] → same screenshots (they're in English; localized ones are a later step).
3. **Save** [Enregistrer]. Listing changes go through review too (hours to a day).

## 4. Check the declarations still match the app
**Policy and programs** [Règles et programmes] → **App content** [Contenu de l'application]: each item should show "Completed". Since 1.3:
- **Ads** [Annonces]: No.
- **In-app purchases**: declared automatically by the products; nothing to fill.
- **Data safety** [Sécurité des données]: unchanged (email and name for sign-in, user IDs, app interactions for the backup; purchases are handled by Google Play and don't add a data type). If Play flags something, the answers are in `store-listing.md` → Data safety.
- **Target audience** [Public cible]: 13+ unchanged. **Content rating** [Classification du contenu]: unchanged (no new user-generated content beyond @names and avatars cut from cards, already declared).

## 5. Release to production (once access is granted)
1. **Test and release** → **Production** → **Create new release** [Créer une release].
2. **Add from library** [Ajouter depuis la bibliothèque] → pick **1.4.1 (10)**: the bundle already on the closed track; no new upload.
3. Paste the same release notes (step 2.4).
4. **Countries / regions** [Pays/Régions] (Production → Countries tab): add the countries you want. The catalog covers Europe, North America, Mexico and Central America, North Africa and the Middle East, Australia and New Zealand: those countries at least. Elsewhere the app works but with a far region.
5. **Staged rollout** [Déploiement progressif]: start at **20 %**.
6. **Next** → check → **Save** → **Send for review**. A first production review can take **a few days** (up to 7).

## 6. After it's live
- **Day 1–2:** Play Console → **Android vitals** [Android Vitals] → crashes and ANRs at 0 or near; **Ratings and reviews** [Notes et avis]. Firebase Console → Firestore → Usage (reads / writes far under the free quota).
- **Day 2–3, all clear:** Production → the release → **Update rollout** [Mettre à jour le déploiement] → **100 %**.
- **Something wrong:** **Halt rollout** [Interrompre le déploiement]; send me the crash (Android vitals → the crash → stack trace). A fix ships as 1.4.2 (version code 11): I bump the version, build, you upload to closed then production the same way.
- **A test purchase** from the Play build: add your Google account as **License tester** [Testeurs de licence] (Settings [Paramètres] → License testing), then buy the Pigeon pass with the test card Play offers ("Test card, always approves"): no real charge, and Plus turns on for 30 days.
- **Promote:** the store page link `https://play.google.com/store/apps/details?id=com.nathanprovin.earlybird`; the in-app invite link gives a friend a welcome card.

## 7. Next versions (reminder)
`app/pubspec.yaml` `version: x.y.z+N`, N always higher than the last upload. Every build: `flutter build appbundle --release` (no `DEV_TOOLS`, no `HIDE_PLUS`). Catalog changes (photos, recordings, series) never need an app release: `py build.py publish`.
