name: Update build.yml

on:
  push:
    branches: [ main ]
  workflow_dispatch:

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Java 17
        uses: actions/setup-java@v4
        with:
          distribution: 'temurin'
          java-version: '17'

      - name: Setup Flutter 3.35.1
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.35.1'
          channel: 'stable'
          cache: true

      - name: Flutter doctor
        run: flutter doctor -v

      - name: Ensure Android project exists
        run: |
          if [ ! -d "android" ]; then
            flutter create --project-name vendolls_whot --org com.ucha.vendolls --platforms android --android-language kotlin --template app .
          else
            echo "android folder already exists, skip flutter create"
          fi

      - name: Patch Gradle, Manifest, AdMob, Name, Icon, Kotlin, Null-fix
        run: |
          python3 - << 'PY'
          import pathlib, re
          # --- Restore main.dart from backup if exists ---
          bak = pathlib.Path('lib/main.dart.bak')
          main = pathlib.Path('lib/main.dart')
          if bak.exists():
              main.write_text(bak.read_text())
              print("restored main.dart from backup")
          # --- Auto-fix null-safety for found ---
          _mt = main.read_text()
          _mt = _mt.replace('found.label', 'found!.label').replace('found.number', 'found!.number').replace('found.shape', 'found!.shape').replace('found.isWhot', 'found!.isWhot')
          # --- Avoid double !! if already fixed ---
          _mt = _mt.replace('found!!.label', 'found!.label').replace('found!!.number', 'found!.number').replace('found!!.shape', 'found!.shape').replace('found!!.isWhot', 'found!.isWhot')
          main.write_text(_mt)
          print("patched main.dart found!. fix")
          # --- Patch AndroidManifest: name + AdMob ---
          manifest = pathlib.Path('android/app/src/main/AndroidManifest.xml')
          if manifest.exists():
              m = manifest.read_text()
              m = re.sub(r'android:label="[^"]*"', 'android:label="veNDolls-Whot"', m)
              if 'ca-app-pub-2915550937953858~3169907946' not in m:
                  m = m.replace('</application>', '    <meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="ca-app-pub-2915550937953858~3169907946" />\n    </application>')
              manifest.write_text(m)
              print("patched AndroidManifest")
          # --- Patch app/build.gradle.kts ---
          p3 = pathlib.Path('android/app/build.gradle.kts')
          t3 = p3.read_text()
          t3 = re.sub(r'minSdk\s*=\s*flutter\.minSdkVersion', 'minSdk = 24', t3)
          t3 = re.sub(r'minSdkVersion\s+\d+', 'minSdkVersion 24', t3)
          t3 = re.sub(r'minSdk\s*=\s*\d+', 'minSdk = 24', t3)
          t3 = re.sub(r'compileSdk\s*=\s*flutter\.compileSdkVersion', 'compileSdk = 36', t3)
          t3 = re.sub(r'compileSdkVersion\s+\d+', 'compileSdkVersion 36', t3)
          t3 = re.sub(r'compileSdk\s*=\s*\d+', 'compileSdk = 36', t3)
          t3 = re.sub(r'ndkVersion\s*=\s*"[^"]+"', 'ndkVersion = "27.0.12077973"', t3)
          t3 = re.sub(r'ndkVersion\s*=\s*flutter\.ndkVersion', 'ndkVersion = "27.0.12077973"', t3)
          if 'ndkVersion' not in t3:
              t3 = t3.replace('namespace = "com.ucha.vendolls"', 'namespace = "com.ucha.vendolls"\n    ndkVersion = "27.0.12077973"')
          p3.write_text(t3)
          print("patched app build.gradle.kts")
          # --- Patch settings.gradle.kts: Kotlin 2.2.0 for flutter_tts ---
          p4 = pathlib.Path('android/settings.gradle.kts')
          if p4.exists():
              t4 = p4.read_text()
              t4 = re.sub(r'org\.jetbrains\.kotlin\.android"\) version "[^"]+"', 'org.jetbrains.kotlin.android") version "2.2.0"', t4)
              t4 = t4.replace('"1.8.0"', '"2.2.0"')
              t4 = t4.replace('"2.0.21"', '"2.2.0"')
              t4 = t4.replace('version "1.8.0"', 'version "2.2.0"')
              t4 = t4.replace('version "2.0.21"', 'version "2.2.0"')
              p4.write_text(t4)
              print("patched settings - kotlin 2.2.0")
          else:
              print("settings.gradle.kts not found - skip")
          print("AFTER:")
          print(p3.read_text()[:2000])
          PY

      - name: Patch pubspec for icon
        run: |
          python3 - << 'PY'
          import pathlib
          p = pathlib.Path('pubspec.yaml')
          t = p.read_text()
          if 'assets/icon.png' not in t:
              t = t.replace('assets:', 'assets:\n    - assets/icon.png')
              p.write_text(t)
          print("pubspec checked")
          PY

      - name: Get packages
        run: flutter pub get

      - name: Build APK release
        run: flutter build apk --release

      - name: Upload APK
        uses: actions/upload-artifact@v4
        with:
          name: vendolls-whot-build2-apk
          path: build/app/outputs/flutter-apk/app-release.apk
          if-no-files-found: error
