#!/bin/bash
# grant_tcc.sh — Grant Accessibility permission that survives rebuilds.
#
# Uses a bundle-ID-only requirement (no CDHash) so permission persists
# across every flutter build without needing to re-run this script.
#
# Usage:
#   ./grant_tcc.sh [path-to-app.app]
#   Default: build/macos/Build/Products/Debug/example.app

set -euo pipefail

APP="${1:-build/macos/Build/Products/Debug/example.app}"

if [ ! -d "$APP" ]; then
  echo "Error: '$APP' not found. Run 'flutter build macos --debug' first."
  exit 1
fi

BUNDLE_ID=$(/usr/libexec/PlistBuddy -c "Print CFBundleIdentifier" "$APP/Contents/Info.plist")
TCC_DB="/Library/Application Support/com.apple.TCC/TCC.db"
NOW=$(date +%s)

echo "App:       $APP"
echo "Bundle ID: $BUNDLE_ID"
echo "Requirement: identifier \"$BUNDLE_ID\" (no CDHash — persists across rebuilds)"

# Use Python + Security framework to convert requirement text → binary blob
# This avoids CDHash so the entry is valid for ALL builds of this bundle ID.
CSREQ_HEX=$(python3 - "$BUNDLE_ID" <<'PYEOF'
import sys, ctypes, binascii

bundle_id = sys.argv[1]
req_text = f'identifier "{bundle_id}"'

Sec = ctypes.cdll.LoadLibrary('/System/Library/Frameworks/Security.framework/Security')
CF  = ctypes.cdll.LoadLibrary('/System/Library/Frameworks/CoreFoundation.framework/CoreFoundation')

CF.CFStringCreateWithCString.restype  = ctypes.c_void_p
CF.CFStringCreateWithCString.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_uint32]
Sec.SecRequirementCreateWithString.restype  = ctypes.c_int32
Sec.SecRequirementCreateWithString.argtypes = [ctypes.c_void_p, ctypes.c_uint32, ctypes.POINTER(ctypes.c_void_p)]
Sec.SecRequirementCopyData.restype  = ctypes.c_int32
Sec.SecRequirementCopyData.argtypes = [ctypes.c_void_p, ctypes.c_uint32, ctypes.POINTER(ctypes.c_void_p)]
CF.CFDataGetLength.restype  = ctypes.c_long
CF.CFDataGetLength.argtypes = [ctypes.c_void_p]
CF.CFDataGetBytePtr.restype  = ctypes.POINTER(ctypes.c_uint8)
CF.CFDataGetBytePtr.argtypes = [ctypes.c_void_p]
CF.CFRelease.restype  = None
CF.CFRelease.argtypes = [ctypes.c_void_p]

kCFStringEncodingUTF8 = 0x08000100
text_cf = CF.CFStringCreateWithCString(None, req_text.encode(), kCFStringEncodingUTF8)
req_ref = ctypes.c_void_p()
if Sec.SecRequirementCreateWithString(text_cf, 0, ctypes.byref(req_ref)) != 0:
    sys.exit(1)
CF.CFRelease(text_cf)

data_ref = ctypes.c_void_p()
if Sec.SecRequirementCopyData(req_ref, 0, ctypes.byref(data_ref)) != 0:
    sys.exit(1)
CF.CFRelease(req_ref)

length = CF.CFDataGetLength(data_ref)
ptr    = CF.CFDataGetBytePtr(data_ref)
print(binascii.hexlify(bytes(ptr[:length])).decode())
CF.CFRelease(data_ref)
PYEOF
)

echo "CSReq hex: ${CSREQ_HEX:0:48}..."
echo ""
echo "Writing to system TCC database (requires sudo)..."

sudo sqlite3 "$TCC_DB" \
  "INSERT OR REPLACE INTO access \
   (service, client, client_type, auth_value, auth_reason, auth_version, \
    csreq, policy_id, indirect_object_identifier_type, indirect_object_identifier, \
    indirect_object_code_identity, flags, last_modified, pid, pid_version, \
    boot_uuid, last_reminded) \
   VALUES \
   ('kTCCServiceAccessibility', '$BUNDLE_ID', 0, 2, 4, 1, \
    X'$CSREQ_HEX', NULL, NULL, 'UNUSED', \
    NULL, 0, $NOW, NULL, NULL, 'UNUSED', $NOW);"

echo ""
echo "Done! Quit and reopen the app — it will report granted=true."
echo "This entry persists across all future flutter builds."
