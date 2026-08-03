# Ganjoor macOS Widget

A small SwiftUI + WidgetKit macOS app that shows a fresh beyt from Ganjoor.

The widget sends a `GET` request to:

```text
https://c.ganjoor.net/beyt.php
```

It extracts the verse lines and poet name from Ganjoor's JavaScript response, decodes HTML entities such as `&#x200C;`, strips markup, and asks WidgetKit to reload every minute.

## Requirements

- macOS Tahoe 26.6 or later
- Xcode with the macOS 26 SDK

## Run

1. Open `GanjoorTahoeWidget.xcodeproj` in Xcode.
2. Select the `Ganjoor` scheme.
3. Set your signing team if Xcode asks for one.
4. Build and run the app once.
5. Add the `Ganjoor` widget to the desktop from macOS widget editing.

WidgetKit refreshes are budgeted by macOS. The widget requests a new timeline entry every 60 seconds, but the system may occasionally coalesce background reloads.
