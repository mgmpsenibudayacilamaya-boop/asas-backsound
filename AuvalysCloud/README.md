# Auvalys iOS cloud build

This is a clean, independent iOS music-player starter. It is not a conversion of the Android APK. It currently supports importing supported local audio files from Files and playing them inside the app.

The GitHub Actions workflow builds an **unsigned** IPA on a hosted macOS runner. Unsigned does not mean installable. A legitimate signing/sideloading step is still required. Never add Apple ID passwords, signing certificates, private keys, or provisioning profiles to this repository.

A bypassed iPhone may have additional activation or trust restrictions. The build cannot remove Activation Lock or defeat device security. Installation must use a method supported by the actual device state.

Xcode compilation and physical-device testing are pending until the cloud workflow completes and a signed install path is established.