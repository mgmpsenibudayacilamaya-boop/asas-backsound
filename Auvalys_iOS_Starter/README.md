# Auvalys iOS starter

This is an independent iOS implementation scaffold informed by feature areas found during static inspection of the supplied Android APK. It is not a direct APK-to-IPA conversion and does not include the original Android source.

The current scaffold focuses on local music import and playback, metadata, favorites, playback controls, and LRCLIB lyric lookup. Full feature parity with the Android app has not been achieved.

## Cloud build

The repository workflow `.github/workflows/auvalys-ios-cloud-build.yml` uses a hosted macOS runner and Xcode to compile the app and package an **unsigned IPA**.

An unsigned IPA is not installable as-is. It must be signed using a legitimate Apple development/sideloading method. Do not place Apple ID passwords, certificates, private keys, or provisioning profiles in this repository or chat.

A bypassed iPhone may have device-specific activation or signing restrictions. The build process cannot remove Activation Lock or bypass device security restrictions.

## Validation

Swift syntax parsing was performed in a Linux environment. Xcode compilation, simulator testing, device installation, and iOS 26.0.1 testing have not yet been performed.

## Build

Open `AuvalysIOS.xcodeproj` on macOS with Xcode, select the `AuvalysIOS` scheme, configure a valid signing team for device installation, then build and test on an iPhone.
