// SPDX-License-Identifier: Apache-2.0
// Deterministic fail-closed compliance evaluator (EPR Reporter, Ad-Compliance Guard, Supplier Passport Lite).

import { createHash } from 'node:crypto';

export type ComplianceDomain = 'epr-eu' | 'ad-policy' | 'supplier-passport';

export interface EprDeclaration {
  readonly sku: string;
  readonly market: 'DE' | 'FR' | 'EU-OTHER';
  readonly packagingWeightGrams: number;
  readonly recycledContentPct: number;
  readonly producerRegNumber: string;
}

export interface AdCopySubmission {
  readonly campaignId: string;
  readonly platform: 'tiktok' | 'meta' | 'google';
  readonly headline: string;
  readonly body: string;
}

export interface ComplianceVerdict {
  readonly domain: ComplianceDomain;
  readonly passed: boolean;
  readonly violations: readonly string[];
  readonly auditReceiptSha256: string;
  readonly evaluatedAt: string;
}

const BANNED_AD_PATTERNS: readonly { readonly id: string; readonly regex: RegExp; readonly reason: string }[] = [
  { id: 'AD-001', regex: /\b(100%\s*guaranteed|instant\s*cure|miracle)\b/i, reason: 'Unsubstantiated absolute/medical claim.' },
  { id: 'AD-002', regex: /\b(before\s*and\s*after|lose\s+\d+\s*(lbs|kg)\s+in\s+\d+\s*days)\b/i, reason: 'Prohibited body-transformation claim.' },
  { id: 'AD-003', regex: /\b(free\s*money|risk[\s-]*free\s*profit)\b/i, reason: 'Deceptive financial claim.' },
];

function buildReceipt(domain: ComplianceDomain, input: unknown, violations: readonly string[]): ComplianceVerdict {
  const evaluatedAt = new Date().toISOString();
  const digest = createHash('sha256')
    .update(JSON.stringify({ domain, input, violations, evaluatedAt }), 'utf8')
    .digest('hex');
  return { domain, passed: violations.length === 0, violations, auditReceiptSha256: digest, evaluatedAt };
}

export function evaluateEprDeclaration(decl: EprDeclaration): ComplianceVerdict {
  const violations: string[] = [];
  if (!decl.producerRegNumber.trim()) violations.push('EPR-001: Missing national producer registration number (LUCID/CITEO).');
  if (decl.packagingWeightGrams <= 0) violations.push('EPR-002: Packaging weight must be > 0g.');
  if (decl.recycledContentPct < 0 || decl.recycledContentPct > 100) violations.push('EPR-003: Recycled content % out of range (0-100).');
  return buildReceipt('epr-eu', decl, violations);
}

export function evaluateAdCopy(ad: AdCopySubmission): ComplianceVerdict {
  const text = `${ad.headline}\n${ad.body}`;
  const violations: string[] = [];
  for (const rule of BANNED_AD_PATTERNS) {
    if (rule.regex.test(text)) {
      violations.push(`${rule.id}: ${rule.reason}`);
    }
  }
  return buildReceipt('ad-policy', ad, violations);
}
