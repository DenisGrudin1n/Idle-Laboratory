#!/usr/bin/env bash
# Live smoke: upload 3 screenshots then POST Formspree with all fields.
#
# Requires a directory of PNGs via FEEDBACK_E2E_ASSETS_DIR (or CURSOR_ASSETS).
# Optional overrides: FEEDBACK_FORM_URL, FEEDBACK_SCREENSHOT_UPLOAD_URL,
# FEEDBACK_E2E_IMG1 / _IMG2 / _IMG3 (absolute paths).
set -euo pipefail

FORM_URL="${FEEDBACK_FORM_URL:-https://formspree.io/f/mdezeoey}"
UPLOAD_URL="${FEEDBACK_SCREENSHOT_UPLOAD_URL:-https://litterbox.catbox.moe/resources/internals/api.php}"
ASSETS_DIR="${FEEDBACK_E2E_ASSETS_DIR:-${CURSOR_ASSETS:-}}"

if [[ -z "$ASSETS_DIR" && -z "${FEEDBACK_E2E_IMG1:-}" ]]; then
  echo "Set FEEDBACK_E2E_ASSETS_DIR (or CURSOR_ASSETS) to a folder with screenshots,"
  echo "or pass FEEDBACK_E2E_IMG1 / FEEDBACK_E2E_IMG2 / FEEDBACK_E2E_IMG3 absolute paths."
  exit 2
fi

IMG1="${FEEDBACK_E2E_IMG1:-$ASSETS_DIR/Screenshot_2026-12-11_at_16.48.00-ff0d8688-013a-45aa-a60f-d6e2e7c162f7.png}"
IMG2="${FEEDBACK_E2E_IMG2:-$ASSETS_DIR/Screenshot_2026-12-11_at_16.43.03-f3bc1e23-3a91-423d-9b44-a6877d8fd284.png}"
IMG3="${FEEDBACK_E2E_IMG3:-$ASSETS_DIR/Screenshot_2026-12-11_at_02.16.37-e53b8c50-0446-4e78-9253-5e80404b6873.png}"

for f in "$IMG1" "$IMG2" "$IMG3"; do
  [[ -f "$f" ]] || { echo "Missing $f"; exit 2; }
done

echo "Upload host: $UPLOAD_URL"
echo "Form URL: $FORM_URL"

upload() {
  curl -sS -F "reqtype=fileupload" -F "time=72h" -F "fileToUpload=@$1" "$UPLOAD_URL"
}

U1=$(upload "$IMG1")
U2=$(upload "$IMG2")
U3=$(upload "$IMG3")

echo "Uploaded:"
echo "  $U1"
echo "  $U2"
echo "  $U3"

for u in "$U1" "$U2" "$U3"; do
  [[ "$u" == https://* ]] || { echo "Upload did not return HTTPS URL: $u"; exit 3; }
done

MESSAGE=$'E2E feedback test — all fields + 3 screenshots (tool/feedback_e2e_send.sh)\n\nScreenshots:\n1. '"$U1"$'\n2. '"$U2"$'\n3. '"$U3"

CODE=$(curl -sS -o /tmp/feedback_e2e_body.txt -w "%{http_code}" -X POST "$FORM_URL" \
  -H "Accept: application/json" \
  -F "message=$MESSAGE" \
  -F "name=E2E Tester" \
  -F "email=e2e@idle-laboratory.test" \
  -F "category=bug" \
  -F "subject=Idle Laboratory feedback (bug)" \
  -F "screenshot1=$U1" \
  -F "screenshot2=$U2" \
  -F "screenshot3=$U3" \
  -F "screenshots=$U1"$'\n'"$U2"$'\n'"$U3" \
  -F "appVersion=e2e" \
  -F "buildNumber=0" \
  -F "platform=tool" \
  -F "osVersion=darwin" \
  -F "deviceModel=feedback_e2e_send")

echo "Formspree status: $CODE"
cat /tmp/feedback_e2e_body.txt
echo
[[ "$CODE" == 200 || "$CODE" == 201 || "$CODE" == 202 ]] || exit 4
echo "OK — feedback submitted with 3 screenshot URLs."
