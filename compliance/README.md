# Compliance Tracking

This directory contains compliance-related documentation and tracking for the Tier 2 repository.

## Directory Structure

### `/audits`
Contains compliance audit reports and findings.

**Format**: `YYYY-MM-DD_audit.md`

Example:
- `2026-01-29_quarterly-audit.md`
- `2026-02-15_security-audit.md`

### `/reports`
Monthly compliance reports submitted to Tier 1 (CCPR Root).

**Format**: `YYYY-MM_compliance-report.md`

Example:
- `2026-01_report.md`
- `2026-02_report.md`

### `/waivers`
Exception and waiver requests with approval tracking.

**Format**: `YYYY-MM-DD_waiver-{id}.md`

Example:
- `2026-01-29_waiver-001.md` - Temporary exemption for legacy auth system
- `2026-02-01_waiver-002.md` - Delayed implementation of encryption

## Compliance Score Calculation

The overall compliance score is calculated as:

```
Compliance Score = (Met Requirements / Total Requirements) × 100
```

### Scoring Breakdown

- **90-100%**: ✅ Excellent - Full compliance
- **80-89%**: 🟢 Good - Minor issues
- **70-79%**: 🟡 Acceptable - Improvement needed
- **60-69%**: 🟠 Warning - Action required
- **<60%**: 🔴 Critical - Immediate remediation

## Required Reports

### Monthly
- Compliance status summary
- Active waiver count and status
- New findings and remediation
- Upstream sync status

### Quarterly
- Comprehensive audit
- Trend analysis
- Policy effectiveness review
- Recommendations for improvement

## Audit Process

1. **Schedule**: Audits conducted monthly (light) and quarterly (comprehensive)
2. **Scope**: All projects under Tier 2 governance
3. **Criteria**: CCPR Root standards + Tier 2 extensions
4. **Review**: Compliance officer + external auditor (quarterly)
5. **Remediation**: 30-day SLA for high-priority findings

## Waiver Approval Process

1. **Submit**: Use waiver template in this directory
2. **Review**: Compliance officer initial assessment
3. **Approve**: Governance board decision
4. **Track**: Monthly status updates required
5. **Close**: Remediation completed or waiver expires

## Templates

See the following templates:
- `./waivers/_TEMPLATE_waiver.md` - Waiver request template
- `./reports/_TEMPLATE_monthly-report.md` - Monthly report template
- `./audits/_TEMPLATE_audit.md` - Audit report template
