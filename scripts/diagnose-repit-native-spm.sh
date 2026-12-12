#!/usr/bin/env bash
# Diagnose RevenueCat SPM linkage for Repit Native (logs NDJSON for debug session a5c2d4).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LOG="${ROOT}/.cursor/debug-a5c2d4.log"
PROJECT="${ROOT}/RepitNative/Repit.xcodeproj"
TS="$(date +%s)000"

log_json() {
  local hyp="$1" msg="$2" data="$3"
  printf '%s\n' "{\"sessionId\":\"a5c2d4\",\"timestamp\":${TS},\"hypothesisId\":\"${hyp}\",\"location\":\"diagnose-repit-native-spm.sh\",\"message\":\"${msg}\",\"data\":${data}}" >>"$LOG"
}

# #region agent log
WS_RES="${PROJECT}/project.xcworkspace/xcshareddata/swiftpm/Package.resolved"
PJ_RES="${PROJECT}/xcshareddata/swiftpm/Package.resolved"
WS_OK=false; PJ_OK=false
[[ -f "$WS_RES" ]] && WS_OK=true
[[ -f "$PJ_RES" ]] && PJ_OK=true
log_json "H4" "package_resolved_paths" "{\"workspace\":${WS_OK},\"project\":${PJ_OK}}"
# #endregion

AVAIL="$(df -k / | tail -1 | awk '{print $4}')"
# #region agent log
log_json "H5" "disk_free_kb" "{\"availKb\":${AVAIL}}"
# #endregion

RESOLVE_OUT="$(mktemp)"
if (cd "${ROOT}/RepitNative" && xcodebuild -resolvePackageDependencies -project Repit.xcodeproj -scheme Repit >"$RESOLVE_OUT" 2>&1); then
  RC=0
else
  RC=$?
fi
RESOLVED_LINE="$(rg -m1 "Resolved source packages|Resolved|error:" "$RESOLVE_OUT" || true)"
# #region agent log
log_json "H1" "resolve_package_dependencies" "$(jq -nc --argjson rc "$RC" --arg line "$RESOLVED_LINE" '{exitCode:$rc,summary:$line}')"
# #endregion

PBX_NAME="$(rg -m1 'productName = RevenueCat' "${PROJECT}/project.pbxproj" || true)"
# #region agent log
log_json "H3" "pbx_product_name" "{\"line\":\"${PBX_NAME//\"/\\\"}\"}"
# #endregion

DD="$(ls -td "$HOME/Library/Developer/Xcode/DerivedData"/Repit-* 2>/dev/null | head -1 || true)"
PKG_SWIFT="${DD}/SourcePackages/checkouts/purchases-ios/Package.swift"
if [[ -f "$PKG_SWIFT" ]]; then
  HAS_RC="$(rg -c 'name: "RevenueCat"' "$PKG_SWIFT" || echo 0)"
else
  HAS_RC=0
fi
# #region agent log
log_json "H2" "checkout_revenuecat_product" "{\"derivedData\":\"${DD}\",\"packageSwiftExists\":$( [[ -f "$PKG_SWIFT" ]] && echo true || echo false),\"revenueCatLibraryRefs\":${HAS_RC}}"
# #endregion

rm -f "$RESOLVE_OUT"
echo "Wrote diagnostics to ${LOG}"
cat "$LOG" | tail -5