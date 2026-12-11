#!/usr/bin/env bash
# ./build.sh               bin/OpenBreathwork-<watch>.prg for every watch in manifest.xml
# ./build.sh <watch>       only that watch, by its id in manifest.xml
# ./build.sh sim <watch>   build it and run it in the simulator
# ./build.sh store        bin/OpenBreathwork.iq for the Connect IQ Store
set -euo pipefail
cd "$(dirname "$0")"

KEY=keys/developer_key.der
SDKS="$HOME/Library/Application Support/Garmin/ConnectIQ/Sdks"

SDK=$(ls -d "$SDKS"/*/ 2>/dev/null | sort -V | tail -n 1 || true)
SDK=${SDK%/}
if [[ -z "$SDK" || ! -x "$SDK/bin/monkeyc" ]]; then
    echo "No Connect IQ SDK in $SDKS: install one with the Connect IQ SDK Manager." >&2
    exit 1
fi
if ! java -version >/dev/null 2>&1; then
    export PATH="/opt/homebrew/opt/openjdk/bin:$PATH"
fi
if [[ ! -f "$KEY" ]]; then
    cat >&2 <<MSG
Missing $KEY. To create a signing key:
  mkdir -p keys
  openssl genrsa -out keys/developer_key.pem 4096
  openssl pkcs8 -topk8 -inform PEM -outform DER -in keys/developer_key.pem -out $KEY -nocrypt
MSG
    exit 1
fi

monkeyc() { "$SDK/bin/monkeyc" -f monkey.jungle -y "$KEY" -l 3 -r "$@"; }
mkdir -p bin

case "${1:-}" in
store)
    monkeyc -e -o bin/OpenBreathwork.iq
    ;;
sim)
    monkeyc -d "$2" -o "bin/OpenBreathwork-$2.prg"
    "$SDK/bin/connectiq" &
    sleep 5
    "$SDK/bin/monkeydo" "bin/OpenBreathwork-$2.prg" "$2"
    ;;
*)
    for watch in ${1:-$(sed -n 's/.*<iq:product id="\([^"]*\)".*/\1/p' manifest.xml)}; do
        monkeyc -d "$watch" -o "bin/OpenBreathwork-$watch.prg"
    done
    ;;
esac
