<p align="center">
  <img src="Ganjoor/Assets.xcassets/AppIcon.appiconset/icon_256x256.png" width="128" alt="Ganjoor app icon">
</p>

<h1 align="center">Ganjoor</h1>

<p align="center">
  A quiet macOS Tahoe widget for a fresh verse from Ganjoor.
</p>

<p align="center">
  <a href="https://github.com/uidops/ganjoor/releases/latest">Download</a>
  &middot;
  <a href="LICENSE">MIT License</a>
</p>

---

Ganjoor is a small SwiftUI and WidgetKit app for macOS. It fetches a verse from
`https://c.ganjoor.net/beyt.php`, cleans Ganjoor's JavaScript/HTML response, and
renders the poem in a desktop widget with RTL verse text and the poet name set
apart.

<p align="center">
  <img src="docs/assets/screenshot.png" width="720" alt="Ganjoor widget screenshot">
</p>

## Install

```sh
brew tap uidops/brewops
brew install --cask uidops/brewops/ganjoor
```

Or download the latest DMG from
[Releases](https://github.com/uidops/ganjoor/releases/latest).

Open `Ganjoor.app` once, then add the Ganjoor widget from macOS widget editing.

## Build

```sh
xcodebuild \
  -project GanjoorTahoeWidget.xcodeproj \
  -scheme Ganjoor \
  -configuration Release \
  -derivedDataPath build \
  CODE_SIGN_STYLE=Manual \
  CODE_SIGN_IDENTITY=- \
  DEVELOPMENT_TEAM= \
  CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO \
  clean build
```

## Notes

- Requires macOS Tahoe 26.6 or later.
- The widget asks WidgetKit for a new timeline roughly once per minute.
- macOS may coalesce background refreshes depending on system conditions.
