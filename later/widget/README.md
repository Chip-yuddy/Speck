# Home-screen widget and iCloud copy (a later version)

Version 1.0 ships without these, to keep the first build simple. The game already supports them: once the native pieces exist, it sends the pet to the widget and keeps a copy of the save in iCloud by itself.

What's needed:

- `SpeckBridge.swift`: added to the app (instructions at the top of the file).
- `SpeckWidget.swift`: a new Widget Extension target. It needs its own bundle ID (`com.niteshiftstudio.speck.widget`) and provisioning profile, and a second signing entry in `codemagic.yaml`.
- The App Groups capability (`group.com.niteshiftstudio.speck`) on both the app and the widget, and iCloud key-value storage on the app. Both are switched on for the App ID in developer.apple.com, and the profiles regenerated.

The widget's `containerBackground` needs iOS 17, so the widget target's minimum iOS should be 17.
