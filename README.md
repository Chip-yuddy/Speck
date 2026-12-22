# Speck for iOS

This is the iPhone app version of Speck, built with Capacitor 8 in the same layout as Magnet Pool, and set up to build online with Codemagic (no Mac needed).
`src/speck.html` is the same single file that runs in a browser.

## What's in here

- `src/speck.html` is the game, and the only file you normally edit.
- `scripts/build-www.mjs` turns the game into the app version in `www/`. The app version has the hidden testing panel switched off for good, and the build stops with a message if the game would load anything from the internet.
- `ios/` is the Xcode project. It already has:
  - the app icon and launch screen
  - a hidden status bar
  - portrait only, iPhone only
  - the microphone, speech recognition and motion permission wording
  - the encryption declaration, so App Store Connect won't ask on every upload
  - a privacy manifest
  - the plugins for saving, reminders, voice, haptics and pausing
- `assets/art/` holds the 1024 px icon and 2732 px launch artwork.
- `store/` holds:
  - the App Store listing text, review notes, App Privacy and age rating answers (`app-store-listing.md`)
  - six screenshots for the 6.9-inch iPhone slot
  - the checklist for testing on your iPhone (`device-test-checklist.md`)
- `docs/privacy-and-support.html` is the privacy policy and support page, published with GitHub Pages.
- `later/widget/` holds the home-screen widget and iCloud code for a later version. It isn't part of the 1.0 build.

## What the app adds over the web game

- **Saving:** the pet is saved in the app's own storage as well as the web page's, so it survives iOS clearing web data. It's included in iPhone backups.
- **Reminders:** asked for after the first feed. Hungry, starving, grown, tokens found and fully grown. Never between 9pm and 8am. On/off in Settings.
- **Voice:** Apple's speech recognition, through the microphone button in Talk. Stops by itself after a short pause.
- **Haptics:** on strokes, feeding, tokens and shaking.
- **Adverts (Google AdMob):** a banner pops in at the top for 30 seconds after every 3 minutes of play, and the Shop offers a reward advert (+5 tokens, up to 5 a day). Non-personalised, family-rated (General), with Google's UK/EU consent message. The IDs live in `ads.config.json`; `npm run build:test` always uses test adverts.
- **Reminders check:** Settings → Test a reminder sends one in 10 seconds (leave the app to see it).

## One-off setup

### 1. Apple (in your friend's developer account)
1. **App ID** (done): `studio.niteshift.speck`, registered in developer.apple.com as "Speck - Grow your pet your way".
2. **Profiles → +** → **App Store Connect** (under Distribution) → choose the `studio.niteshift.speck` App ID → choose the **Apple Distribution** certificate that Codemagic already uses for Magnet Pool (Codemagic's Code signing identities page shows which one) → name it `Speck App Store` → Generate.
3. **App Store Connect app record** (done): bundle ID `studio.niteshift.speck`, SKU `speck-001`, Apple ID `6850290844`, English (U.K.).
   Still to fill in on its App Information page: **Category** (Primary: Games, with subcategories Simulation and Family) and **Content Rights** (answer No: the game has no third-party content).

### 2. Privacy & support page
This repo is public, so GitHub can publish the page straight from it: **Settings → Pages → Build and deployment**, Source **Deploy from a branch**, branch `main`, folder `/docs`, Save. After a minute it's at
`https://chip-yuddy.github.io/Speck/privacy-and-support.html` (add `#support` on the end for the Support URL).

Because the repo is public, anyone can see the game's code. If you'd rather keep it private, make the repo private and publish the page from a separate public repo instead, the way Magnet Pool does.

### 3. Codemagic
1. **Team settings → codemagic.yaml settings → Code signing identities → iOS provisioning profiles → Fetch profiles**, choose the `Niteshift` key, tick `Speck App Store`, and download it into Codemagic.
2. **Add application** → GitHub → `Chip-yuddy/Speck` → choose **codemagic.yaml** as the project type.

The API key must be the one named exactly `Niteshift` (the Magnet Pool one). That name is in `codemagic.yaml`.

## Building and uploading

In Codemagic, open Speck → **Start new build** → branch `main`, workflow **Speck – App Store**. It takes about 10 to 15 minutes. Codemagic:

1. builds the store version of the game
2. gives it a new build number
3. signs it with your friend's Apple account
4. uploads it to App Store Connect

Apple then takes 10 to 30 minutes to process it, and it appears under **TestFlight**. Add yourself to an internal testing group, install it with the TestFlight app and go through `store/device-test-checklist.md`.

To submit: fill in the listing from `store/app-store-listing.md`, upload the screenshots, answer App Privacy and the age rating as listed there, pick the TestFlight build under **Build**, paste the review notes and press **Add for Review**.

## Updating the game later

Put the new version in `src/speck.html`, raise `MARKETING_VERSION` in `ios/App/App.xcodeproj/project.pbxproj` for a new store version (1.0 → 1.1), and start a new Codemagic build. The build number goes up by itself.

**If you ever use a Mac instead:** run `npm install` then `npm run ios`. In Xcode, tick **Automatically manage signing** and pick your friend's team, then use **Product > Archive > Distribute App**. `npm run build:test` makes a version with the testing panel left in (7 taps on the Day pill).

## Not tested yet

This project was prepared without a Mac or an iPhone, so these are untested until the first Codemagic build and TestFlight:

- building in Xcode
- the app on a real phone: voice, reminders, haptics, saving, notch layout
- Apple's review

The game itself, both web builds and the app's saving, reminder and voice code were tested in a browser with a stand-in for the phone's plugins.
