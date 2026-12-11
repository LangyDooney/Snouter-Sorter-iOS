# Snouter Sorter for iOS

SwiftUI + WKWebView companion app for FRC Team 1902 Exploding Bacon.

## Build

GitHub Actions builds an unsigned iOS IPA on a hosted macOS runner after pushes to `main`, or manually from the Actions tab.

The workflow generates the 1024px app icon from `Assets/AppIcon.svg`, generates the Xcode project with XcodeGen, builds, and uploads an unsigned IPA artifact.

## Install

Download the `Snouter-Sorter-iOS-unsigned-IPA` artifact from a successful Actions run and import it into AltStore Classic. AltStore signs it with your Apple Account before installation.

## App details

- Bundle ID: `org.explodingbacon.snouter.ios`
- iOS deployment target: iOS 15
- iPhone and iPad
- Team orange: `#EE4C23`
- Team green: `#50B04D`
- Website: https://snouter-sorter.floot.app

## Offline behavior

The app uses WKWebView's persistent website data store and a disk-backed HTTP cache. Requests prefer cached responses, and when the device is offline the app asks WebKit to use cached responses only. The website's own IndexedDB inventory cache is retained by the persistent data store as well.

For best results, open the app online at least once after installing and allow the inventory to load. Offline access depends on the website resources having been cached previously and on the website's own offline inventory support. This wrapper does not bypass server authentication or invent unsaved server data.

## Layout

The web view receives a mobile viewport declaration to prevent desktop-width scaling on notched iPhones. The native shell expands to the available screen area and keeps its header compact.
