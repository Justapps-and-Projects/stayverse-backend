#!/usr/bin/env bash
# Flutter release builds only. Expo builds use the app-specific EAS profiles.
set -euo pipefail
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP="${1:-both}"
PLATFORM="${2:-android}"
case "$APP" in user|agent|both) ;; *) echo 'Usage: build-mobile-releases.sh user|agent|both android|ios' >&2; exit 2;; esac
case "$PLATFORM" in android|ios) ;; *) echo 'Platform must be android or ios' >&2; exit 2;; esac
if [[ "$PLATFORM" == ios ]]; then
  xcodebuild -version >/dev/null # Full Xcode is mandatory; never fall back to unsigned/debug output.
fi
build_app() {
  local app="$1"
  local app_dir="$ROOT/stayverse-${app}-app-master"
  local out="$ROOT/release-artifacts/stayverse-${app}/$PLATFORM"
  mkdir -p "$out"
  (
    cd "$app_dir"
    flutter pub get --enforce-lockfile
    flutter analyze --no-pub
    flutter test --no-pub
    if [[ "$PLATFORM" == android ]]; then
      test -f android/key.properties || { echo 'Missing release signing configuration' >&2; exit 1; }
      flutter build apk --release --no-pub # Universal: no --split-per-abi or arm64-only flags.
      flutter build appbundle --release --no-pub
      cp build/app/outputs/flutter-apk/app-release.apk "$out/stayverse-${app}-release.apk"
      cp build/app/outputs/bundle/release/app-release.aab "$out/stayverse-${app}-release.aab"
    else
      flutter build ipa --release --no-pub --export-method app-store
      shopt -s nullglob
      local ipas=(build/ios/ipa/*.ipa)
      [[ ${#ipas[@]} -eq 1 ]] || { echo 'Expected exactly one signed IPA' >&2; exit 1; }
      cp "${ipas[0]}" "$out/stayverse-${app}-release.ipa"
    fi
  )
  python3 - "$ROOT" "$out" <<'PY'
import hashlib,json,subprocess,sys
from datetime import datetime,timezone
from pathlib import Path
root,out=map(Path,sys.argv[1:])
commit=subprocess.check_output(['git','rev-parse','HEAD'],cwd=root,text=True).strip()
dirty=bool(subprocess.check_output(['git','status','--porcelain','--untracked-files=no'],cwd=root,text=True))
files=[{'path':str(p),'size':p.stat().st_size,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()} for p in out.iterdir() if p.suffix in ('.apk','.aab','.ipa')]
(out/'build-provenance.json').write_text(json.dumps({'builtAt':datetime.now(timezone.utc).isoformat(),'sourceCommit':commit,'dirtyWorkingTree':dirty,'deviceValidated':False,'productionReady':False,'artifacts':files},indent=2)+'\n')
PY
  echo "Built artifacts in $out. Signing continuity, installation and functional release gates remain separate."
}
if [[ "$APP" == both ]]; then build_app user; build_app agent; else build_app "$APP"; fi
