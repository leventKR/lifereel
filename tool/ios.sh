#!/bin/sh
# LifeReel iOS helper (macOS). Reads every key from env/app.json.
#
#   sh tool/ios.sh check     # what is filled in, what is missing
#   sh tool/ios.sh run       # run on the connected iPhone (debug)
#   sh tool/ios.sh release   # run the release build on the iPhone
#   sh tool/ios.sh ipa       # build the App Store archive (.ipa) for upload
set -e
cd "$(dirname "$0")/.."

ENV_FILE="env/app.json"
PLIST="ios/Runner/GoogleService-Info.plist"

value() {
  # Prints the value of key $1 from env/app.json (empty if missing).
  sed -n "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\".*/\1/p" "$ENV_FILE" | head -n 1
}

check() {
  ok=1
  echo "== LifeReel iOS config =="
  [ -f "$ENV_FILE" ] || { echo "MISSING  $ENV_FILE"; exit 1; }
  key=$(value REVENUECAT_IOS_KEY)
  case "$key" in
    appl_*) echo "OK       REVENUECAT_IOS_KEY" ;;
    "") echo "MISSING  REVENUECAT_IOS_KEY  (paywall will say the store is not linked)"; ok=0 ;;
    *) echo "WRONG    REVENUECAT_IOS_KEY must start with appl_"; ok=0 ;;
  esac
  if [ -n "$(value APP_STORE_ID)" ]; then
    echo "OK       APP_STORE_ID"
  else
    echo "optional APP_STORE_ID  (only hides the 'Rate LifeReel' row until set)"
  fi
  echo "info     LEGAL_BASE_URL = $(value LEGAL_BASE_URL)"
  if [ -f "$PLIST" ]; then
    echo "OK       $PLIST (Firebase Analytics + Crashlytics ON)"
  else
    echo "MISSING  $PLIST (app runs, Firebase OFF)"
    ok=0
  fi
  [ "$ok" = 1 ] && echo "All set." || echo "Fill in the items above (see store/KURULUM.md)."
}

case "${1:-check}" in
  check) check ;;
  run) check; flutter run --dart-define-from-file="$ENV_FILE" ;;
  release) check; flutter run --release --dart-define-from-file="$ENV_FILE" ;;
  ipa)
    check
    flutter build ipa --release --dart-define-from-file="$ENV_FILE"
    echo
    echo "Upload: open build/ios/archive/Runner.xcarchive in Xcode (Organizer) -> Distribute App -> App Store Connect,"
    echo "or drag build/ios/ipa/*.ipa into the Transporter app."
    ;;
  *) echo "usage: sh tool/ios.sh [check|run|release|ipa]"; exit 1 ;;
esac
