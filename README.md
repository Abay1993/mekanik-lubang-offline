# Pocket Pit — offline Android arcade starter

Pocket Pit is an original, self-contained arcade game: guide a growing shadow across a neon arena, swallow objects small enough to fit, and score as much as possible in 60 seconds. It runs without a network connection and saves the best score locally.

## Play

- Touch and drag on Android, or click and drag on desktop, to guide the pit.
- WASD / arrow keys also work in the desktop editor.
- Objects must be smaller than the pit to be collected.
- When the timer ends, tap/click to start another round.

## Open and run

1. Install Godot 4.3 or later.
2. In Godot, choose **Import** and select this repository's `project.godot`.
3. Press **F6** (or **F5**) to run the game.

No network service, third-party game assets, or external runtime dependencies are used.

## Export an Android APK

The project source is ready for Android export, but this repository does not include a compiled APK. To build one locally:

1. Install the Android SDK and Java JDK supported by your Godot version, then configure their paths in **Editor Settings → Export → Android**.
2. Install Godot's matching export templates from **Editor → Manage Export Templates**.
3. Open **Project → Export**, add an **Android** preset, and set a unique package identifier (for example `com.abay1993.pocketpit`).
4. For a test build, enable ** APK** output in the preset and export to `PocketPit.apk`.
5. For a distributable/release build, configure signing in the preset. Keep keystore credentials private and back them up securely.
6. Transfer the APK to your Android device and install it. Android may ask you to allow installation from that source.

The game needs no permissions for internet access. You can play after installation with airplane mode enabled.

## Project contents

- `project.godot` — project settings and portrait layout.
- `scenes/main.tscn` — the single game scene.
- `scripts/main.gd` — gameplay, drawing, touch/keyboard controls, timer, and local best-score save.

## Note

This is an original game using generic arcade mechanics and original procedural visuals; it is not a copy of Hole.io and does not include its name, code, or assets.
