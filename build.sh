#!/usr/bin/env bash
set -e

npm init -y
npm install @capacitor/core@6 @capacitor/cli@6 @capacitor/android@6 @capacitor/assets@3

mkdir -p www assets
cp index.html www/index.html
cp icon.png assets/icon.png

npx cap init "SecondScan Pro" "com.secondscan.pro" --web-dir www
npx cap add android

npx capacitor-assets generate --android --iconBackgroundColor '#0f1115' --splashBackgroundColor '#0f1115'
npx cap sync android

python3 - << 'EOF'
path = "android/app/src/main/AndroidManifest.xml"
with open(path, "r", encoding="utf-8") as f:
    txt = f.read()
perms = '''    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.CAMERA" />
    <uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32" />
    <uses-feature android:name="android.hardware.camera" android:required="false" />'''
if "android.permission.CAMERA" not in txt:
    txt = txt.replace("<application", perms + "\n    <application", 1)
with open(path, "w", encoding="utf-8") as f:
    f.write(txt)
EOF

cd android
chmod +x gradlew
./gradlew assembleDebug
