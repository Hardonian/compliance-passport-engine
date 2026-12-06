// SPDX-License-Identifier: Apache-2.0
// Supplier Passport Lite & EPR Compliance Dossier (Typst)

#set page(margin: 2cm)
#set text(font: "Liberation Sans", size: 10pt)

#let data = json("passport-input.json")

= Supplier Passport & EPR Compliance Dossier
*Passport ID:* #data.passportId \
*Supplier:* #data.supplierName \
*Market:* #data.market \
*Audit Receipt (SHA-256):* `#data.auditReceiptSha256`

#line(length: 100%)

== Verification Summary
- *Status:* #if data.passed [PASS — Cleared for Listing] else [FAIL — Remediation Required]
- *SKU:* #data.sku
- *Packaging Weight:* #data.packagingWeightGrams g (#data.recycledContentPct% recycled)
- *Producer Registration:* #data.producerRegNumber
