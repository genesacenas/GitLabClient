#!/bin/bash
# Build without Gradle: aapt2 -> javac -> d8 -> zipalign -> apksigner.
# Needs: JDK 8+, Android SDK with build-tools and one platform (android.jar).
set -e
cd "$(dirname "$0")"
SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}"
BT=$(ls -d "$SDK"/build-tools/* | sort -V | tail -1)
AJAR=$(ls -d "$SDK"/platforms/android-*/android.jar | sort -V | tail -1)
echo "build-tools: $BT"; echo "android.jar: $AJAR"

rm -rf build; mkdir -p build/gen build/classes
"$BT/aapt2" compile --dir res -o build/res.zip
"$BT/aapt2" link -o build/base.apk -I "$AJAR" --manifest AndroidManifest.xml \
    --java build/gen --min-sdk-version 24 --target-sdk-version 33 build/res.zip
javac -Xlint:-options -source 8 -target 8 -bootclasspath "$AJAR" -d build/classes \
    $(find src build/gen -name '*.java')
"$BT/d8" --lib "$AJAR" --min-api 24 --output build $(find build/classes -name '*.class')
cp build/base.apk build/app.apk
(cd build && zip -q -j app.apk classes.dex)
"$BT/zipalign" -f 4 build/app.apk build/aligned.apk
[ -f debug.keystore ] || keytool -genkeypair -keystore debug.keystore -storepass android -keypass android \
    -alias debug -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Debug"
"$BT/apksigner" sign --ks debug.keystore --ks-pass pass:android --key-pass pass:android \
    --out GitLabClient.apk build/aligned.apk
echo "Built GitLabClient.apk"
