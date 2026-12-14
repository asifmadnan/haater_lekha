# Haater Lekha — Release Notes

## Android Signing Keystore

| Field | Value |
|---|---|
| File | `android/app/keystore.jks` |
| Alias | `upload` |
| Store password | `DhinDhumDhinak19&!` |
| Key password | `DhinDhumDhinak19&!` |
| Format | PKCS12 |
| Validity | 10,000 days (~27 years) |
| DN | CN=Asif M Adnan, O=Asif M Adnan, L=Yonkers, ST=NY, C=US |

**IMPORTANT:** Keep a backup of `android/app/keystore.jks` somewhere safe (iCloud, external drive).  
If lost, you can NEVER update the app on Play Store — Google will not reset it.  
The keystore and `android/key.properties` are in `.gitignore` and are NOT in GitHub.

## Play Console

| Field | Value |
|---|---|
| Developer name | Asif M Adnan |
| Account ID | 5739424903865830510 |
| Account type | Personal / Non-trader |
| Website | https://asifmadnan.github.io/haater_lekha/ |
| Bundle ID | com.asifadnan.haaterlekha |

## Build Commands

```bash
# Release AAB (for Play Store)
flutter build appbundle --release

# Release APK (for sideloading/testing)
flutter build apk --release

# Install release on physical device
flutter run -d <device_id> --release
```

## Version Gate (Remote Config)

Config file: `docs/config.json` → https://asifmadnan.github.io/haater_lekha/config.json  
Edit this file to warn or sunset any version. No app update needed.  
All dates must be UTC (e.g. `"2027-06-01T00:00:00"`).

| Field | Meaning |
|---|---|
| `min_version` | Versions below this get warned or blocked |
| `warn_date` | UTC date to start showing the warning dialog |
| `block_date` | UTC date to hard-block the app (non-dismissible) |
| `message` | Custom message shown in the dialog |
| `store_ios` | iOS App Store URL (update when iOS is live) |
| `store_android` | Play Store URL |

## Versioning

- Current: `1.0.0+1` (pubspec.yaml)
- To bump: update `version:` in `pubspec.yaml` AND `kAppVersion` in `lib/app_version.dart`
- v1.0.0 is free on both iOS and Android

## App Store / Play Store URLs

- Play Store: https://play.google.com/store/apps/details?id=com.asifadnan.haaterlekha
- App Store: *(pending — update store_ios in config.json once live)*
