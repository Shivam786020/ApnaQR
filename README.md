# ApnaQR — Flutter App

Store, create and access QR codes offline.

## Project structure

```
lib/
├── main.dart                  # Entry point + bottom nav
├── theme/
│   └── app_theme.dart         # Colors, text styles, component themes
├── models/
│   └── qr_item.dart           # QRItem model + sample data
├── widgets/
│   └── common_widgets.dart    # Reusable UI components
└── screens/
    ├── home_screen.dart        # Home with pinned QR + quick actions
    ├── saved_screen.dart       # Collection with filter tabs + swipe-delete
    ├── add_qr_screen.dart      # Scan + create QR (payment/wifi/contact/website)
    ├── profile_screen.dart     # Stats + settings + logout
    └── qr_detail_screen.dart  # Full QR view with share/download/delete
```

## Setup

### 1. Install dependencies
```bash
flutter pub get
```

### 2. Run on device/emulator
```bash
flutter run
```

### 3. Add QR rendering (qr_flutter)
In `qr_detail_screen.dart`, replace the placeholder `Icon(Icons.qr_code_2)` with:
```dart
import 'package:qr_flutter/qr_flutter.dart';

QrImageView(
  data: item.data,
  version: QrVersions.auto,
  size: 200,
  eyeStyle: const QrEyeStyle(
    eyeShape: QrEyeShape.square,
    color: Colors.black87,
  ),
  dataModuleStyle: const QrDataModuleStyle(
    dataModuleShape: QrDataModuleShape.square,
    color: Colors.black87,
  ),
)
```

### 4. Add camera scanning (mobile_scanner)
In `add_qr_screen.dart`, replace `_launchScanner()` with:
```dart
void _launchScanner() {
  Navigator.push(context, MaterialPageRoute(
    builder: (_) => MobileScanner(
      onDetect: (capture) {
        final code = capture.barcodes.first.rawValue ?? '';
        Navigator.pop(context);
        // Save the scanned code
      },
    ),
  ));
}
```

### 5. Offline storage with Hive
Add `@HiveType` annotation to `QRItem` and run:
```bash
flutter pub run build_runner build
```
Then use `Hive.box<QRItem>('qrItems')` instead of `sampleQRItems`.

### 6. Firebase setup
Follow the FlutterFire CLI setup:
```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

## Android permissions
Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.INTERNET"/>
```

## iOS permissions
Add to `ios/Runner/Info.plist`:
```xml
<key>NSCameraUsageDescription</key>
<string>Camera is used to scan QR codes</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Used to save and load QR images</string>
```
