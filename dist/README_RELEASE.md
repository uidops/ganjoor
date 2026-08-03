# Ganjoor 1.0 Release

Artifact:

```text
Ganjoor-1.0-macOS-Tahoe.zip
```

This ZIP contains `Ganjoor.app`, built for macOS Tahoe 26.x with the embedded `GanjoorWidget.appex` WidgetKit extension.

Build command used:

```bash
env -u LD -u LDFLAGS -u CC -u CXX xcodebuild \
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

The app is ad-hoc signed, which is enough for local testing and manual installation on this Mac. For a true public release, sign with a Developer ID Application certificate and notarize with Apple before distribution.
