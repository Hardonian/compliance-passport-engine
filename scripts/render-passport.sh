#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

INPUT_JSON="${1:-templates/passport-input.json}"
OUT_PDF="${2:-dist/supplier-passport.pdf}"
mkdir -p "$(dirname "$OUT_PDF")"

if [[ ! -f "$INPUT_JSON" ]]; then
  cat <<'JSON' > "$INPUT_JSON"
{
  "passportId": "SP-2026-0001",
  "supplierName": "Hardonia Verified Partner",
  "market": "DE",
  "sku": "HRD-001",
  "packagingWeightGrams": 45,
  "recycledContentPct": 60,
  "producerRegNumber": "DE1234567890123",
  "passed": true,
  "auditReceiptSha256": "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
}
JSON
fi

if command -v typst >/dev/null 2>&1; then
  typst compile templates/supplier-passport.typ "$OUT_PDF"
  echo "[OK] Compiled Typst PDF: ${OUT_PDF}"
else
  OUT_MD="${OUT_PDF%.pdf}.md"
  echo "# Supplier Passport Fallback Dossier" > "$OUT_MD"
  echo '```json' >> "$OUT_MD"
  cat "$INPUT_JSON" >> "$OUT_MD"
  echo '```' >> "$OUT_MD"
  echo "[FALLBACK] typst binary not installed. Generated Markdown dossier: ${OUT_MD}"
fi
