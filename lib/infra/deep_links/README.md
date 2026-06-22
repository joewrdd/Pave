# Deep links

Custom URL scheme handling. Routes `<scheme>://<host>/<path>?<query>` to typed application events via pluggable parsers.

## Public API

```dart
// Resolution
final deepLinks = Get.find<DeepLinkService>();

// Cold-start link (call once after bindings, before navigator builds)
final initial = await deepLinks.getInitialLink();
if (initial != null) {
  Get.toNamed(initial.route, arguments: initial.params);
}

// Live links
deepLinks.linkStream.listen((event) {
  Get.toNamed(event.route, arguments: event.params);
});

// Custom parser
deepLinks.registerParser(MyFeatureParser());

// Allowlist guard
deepLinks.registerParser(
  AllowlistDeepLinkParser(
    delegate: DefaultDeepLinkParser(scheme: 'myapp'),
    allowed: {'/home', '/post', '/profile'},
  ),
);
```

## Capability setup (manual)

The brick adds the Dart code and registers the service. **You must add the platform manifests yourself.**

### iOS — `ios/Runner/Info.plist`

Add inside the top-level `<dict>`:

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLName</key>
        <string>com.example.myapp</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>myapp</string>
        </array>
    </dict>
</array>
```

Replace `myapp` with your scheme. Replace `com.example.myapp` with your bundle id.

### Android — `android/app/src/main/AndroidManifest.xml`

Add inside the `<activity android:name=".MainActivity" ...>`:

```xml
<intent-filter android:autoVerify="false">
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data android:scheme="myapp" />
</intent-filter>
```

Replace `myapp` with your scheme.

### Test it

iOS simulator:

```bash
xcrun simctl openurl booted myapp://post/123
```

Android emulator:

```bash
adb shell am start -W -a android.intent.action.VIEW -d "myapp://post/123" com.example.myapp
```

## Architecture

| Layer | File | Purpose |
|-------|------|---------|
| Contract | `i_deep_link_service.dart` | Public protocol consumed by features |
| Impl | `deep_link_service.dart` | app_links backed concrete service |
| Event | `deep_link_event.dart` | Typed value emitted on activation |
| Parser | `deep_link_parser.dart` | Plug-in URI → event resolution |
| Errors | `deep_link_exception.dart` | Typed exceptions |

## Security notes

- Use `AllowlistDeepLinkParser` in production to gate which routes can be reached via URL. Without it, any route name a malicious link includes will navigate, which is an open redirect risk.
- Never trust deep link parameters as authenticated input. Re-verify auth state on the destination route.
- For sensitive flows (payments, account changes), require the user to confirm intent on arrival rather than auto-completing the action from URL params.

## Next steps

The `universal-links` module extends this service to handle `https://` URLs via Apple Associated Domains and Android App Links.
