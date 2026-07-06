# Renew Server iOS

This is an iOS Swift port of the Android `direct-web-app.apk` project. It uses UIKit and `WKWebView` with three main tabs:

- Temp Mail: opens `https://temp-mail.org/en/`
- Generator: creates random profile data and reads the email/password from Temp Mail
- Rithmic: opens `https://signup.rithmic.com/apps.html#sign-up&customer=AMPGlobal` and injects the generated profile into visible form fields

## Open In Xcode

1. Copy the `ios/RenewServer` folder to a Mac.
2. Open `RenewServer.xcodeproj` in Xcode.
3. Select the `RenewServer` target.
4. In **Signing & Capabilities**, choose your Apple development team.
5. Change the bundle identifier if Xcode asks for a unique value.
6. Connect your iPhone and run the app.

## Build IPA

On a Mac with Xcode installed:

```sh
cd ios/RenewServer
chmod +x build-ipa.sh
./build-ipa.sh YOUR_DEVELOPMENT_TEAM_ID
```

The script creates:

- `build/RenewServer.xcarchive`
- `build/RenewServer.ipa`

If your Xcode version rejects the default export method, pass another method as the second argument:

```sh
./build-ipa.sh YOUR_DEVELOPMENT_TEAM_ID development
```

For sideloading without a paid Apple Developer account, it is often easier to open the project in Xcode, select your free Apple ID team, run it directly on the iPhone, then trust the developer profile on the device.

## Notes

Some websites block automation or change their field names over time. If the Rithmic form changes, update the JavaScript in `RenewServer/MainViewController.swift`.
