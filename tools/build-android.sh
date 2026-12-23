#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
umask 077
if [[ -f .localdev/android-env ]]; then source .localdev/android-env; fi
keys="${FB_BIKE_KEYS:-$PWD/.localdev/android-signing}"
store="$keys/fbbike.p12"
pass="$keys/password"
if [[ "${1:-}" == --init-key ]]; then
  command -v keytool >/dev/null
  mkdir -p "$keys"
  if [[ -e "$pass" || -e "$store" ]]; then
    echo "Firma già presente. Non verrà sovrascritta." >&2
    exit 1
  fi
  python3 -c 'import secrets,sys; open(sys.argv[1],"x").write(secrets.token_hex(32))' "$pass"
  keytool -genkeypair -storetype PKCS12 -keystore "$store" -storepass:file "$pass" \
    -alias fbbike -keyalg RSA -keysize 3072 -validity 10000 -dname "CN=FB-BIKE"
  echo "Firma creata. Conserva una copia privata di entrambi i file prima di distribuire il gioco."
  exit
fi
if [[ ! -s "$store" || ! -s "$pass" ]]; then
  echo "Ripristina la firma originale. Solo per la prima versione esegui tools/build-android.sh --init-key." >&2
  exit 1
fi
: "${JAVA_HOME:?Configura il JDK 17}"
sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}"
bt=$(find "$sdk/build-tools" -mindepth 1 -maxdepth 1 -type d | sort -V | tail -1)
export PATH="$JAVA_HOME/bin:$bt:$PATH"
signer=("$bt/apksigner")
if [[ -f "$bt/apksigner.jar" ]]; then signer=(java -jar "$bt/apksigner.jar"); fi
export XDG_DATA_HOME="$PWD/.localdev/data" XDG_CONFIG_HOME="$PWD/.localdev/android-config" XDG_CACHE_HOME="$PWD/.localdev/cache"
templates="$XDG_DATA_HOME/godot/export_templates/4.7.stable"
mkdir -p "$templates" "$XDG_CONFIG_HOME/godot" builds/android
touch builds/.gdignore
archive="${TEMPLATE_ARCHIVE:-.localdev/templates.zip}"
if [[ -f "$archive" ]]; then unzip -jo "$archive" 'templates/android_*.apk' -d "$templates"; fi
printf '[gd_resource type="EditorSettings" format=3]\n\n[resource]\nexport/android/java_sdk_path = "%s"\nexport/android/android_sdk_path = "%s"\n' \
  "$JAVA_HOME" "$sdk" > "$XDG_CONFIG_HOME/godot/editor_settings-4.7.tres"
godot="${GODOT_BIN:-.localdev/godot}"
"$godot" --headless --import
"$godot" --headless --export-release Android builds/android/unsigned.apk
cd builds/android
zipalign -c 4 unsigned.apk
"${signer[@]}" sign --ks "$store" --ks-key-alias fbbike --ks-pass "file:$pass" \
  --v4-signing-enabled false --out verified.apk unsigned.apk
"${signer[@]}" verify --verbose verified.apk
aapt dump badging verified.apk > manifest.txt
grep -F "package: name='it.fbbike.game'" manifest.txt
grep -F "native-code: 'arm64-v8a'" manifest.txt
grep -F "android.hardware.screen.portrait" manifest.txt
if grep -q 'android.permission.INTERNET' manifest.txt; then exit 1; fi
mv verified.apk FB-Bike.apk
echo "APK firmato e verificato in builds/android/FB-Bike.apk"
