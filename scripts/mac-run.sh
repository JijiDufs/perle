#!/bin/zsh
# Lance l'app iOS directement sur le Mac (« Mon Mac, conçu pour iPhone »), sans simulateur : bien plus léger qu'un
# simulateur sur un Mac à 8 Go. La charnière et le pli du Duo se simulent avec -SimulatedHinge -SimulatedFold.
# La première fois, Xcode inscrit ce Mac comme appareil de test de l'équipe (accord de Jules, 2026-12-04).
# Usage : scripts/mac-run.sh [arguments de l'app…]
#         ex. scripts/mac-run.sh -NoSound -NoLogin -StartTab house -SimulatedHinge -SimulatedFold
#         BUILD_ONLY=1 scripts/mac-run.sh   (construire sans lancer)
# Partie de test : SEED_MAC=1 python3 scripts/app-store-visuels/seed.py white lagon 10 400 0   (app fermée)
set -euo pipefail
cd "$(dirname "$0")/.."
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer

# Même clé d'API d'équipe que scripts/testflight.sh (jamais dans le dépôt).
KEY_ID=$(sed -n 's/^KEY_ID=//p' scripts/testflight.sh)
ISSUER_ID=$(sed -n 's/^ISSUER_ID=//p' scripts/testflight.sh)
KEY_PATH="$HOME/.appstoreconnect/private_keys/AuthKey_$KEY_ID.p8"

nice -n 10 xcodebuild build -project ios/PearlInc.xcodeproj -scheme PearlInc -configuration Debug \
  -destination 'platform=macOS,arch=arm64,variant=Designed for iPad' -derivedDataPath build/mac -jobs 3 \
  -allowProvisioningUpdates -allowProvisioningDeviceRegistration \
  -authenticationKeyPath "$KEY_PATH" -authenticationKeyID "$KEY_ID" -authenticationKeyIssuerID "$ISSUER_ID" 2>&1 \
  | grep -E "error|BUILD" | sort -u

APP=build/mac/Build/Products/Debug-iphoneos/PearlInc.app
[[ -d "$APP" ]] || { echo "pas d'app construite" >&2; exit 1 }
[[ -n "${BUILD_ONLY:-}" ]] && exit 0
pkill -x PearlInc 2>/dev/null || true
# macOS ne transmet pas les arguments à une app iOS : on les écrit dans ses réglages (lus en Debug par
# ProcessInfo.hasFlag ; les paires « -Clé valeur » deviennent des réglages, comme le ferait le lancement).
PREFS=(~/Library/Containers/*/Data/Library/Preferences/app.pearlinc.PearlInc.plist(N))
if (( $#PREFS )); then
  for key in StartTab SimulatedHingeStart OysterSkin LagoonStyle OysterTestAngle; do defaults delete "$PREFS[1]" $key 2>/dev/null || true; done
  flags=()
  while (( $# )); do
    case "$1" in
      -StartTab|-SimulatedHingeStart|-OysterSkin|-LagoonStyle|-OysterTestAngle) defaults write "$PREFS[1]" "${1#-}" "$2"; shift 2 ;;
      *) flags+=("$1"); shift ;;
    esac
  done
  defaults write "$PREFS[1]" DebugFlags "${flags[*]}"
else
  echo "Premier lancement : relance la commande ensuite pour que les options soient prises en compte." >&2
fi
# macOS n'ouvre une app iOS que dans cet emballage (comme celles de l'App Store) : Wrapper/ + lien WrappedBundle.
RUN=build/mac/run/PearlInc.app
rm -rf build/mac/run && mkdir -p "$RUN/Wrapper"
cp -R "$APP" "$RUN/Wrapper/" && ln -s Wrapper/PearlInc.app "$RUN/WrappedBundle"
open -n "$RUN"
