# CCPR Tier 2 Repository

This is a **Tier 2** repository under the Corporate Compliance, Policy, and Regulatory (CCPR) framework.

## Repository Classification

**Tier Level**: 2 - Project Implementation
**Upstream Repository**: [ekuris-repos/ccpr-root](https://github.com/ekuris-repos/ccpr-root)
**Governance Model**: Inherits from CCPR Root with project-specific extensions

## Purpose

Tier 2 repositories are project-specific implementations that:
- Inherit base standards and governance from CCPR Root (Tier 1)
- Implement project-specific compliance requirements
- Maintain alignment with organizational standards
- Provide implementation templates and patterns

## Structure

```
ccpr_tier2/
├── .github/                 # Inherited GitHub configurations
│   ├── agents/             # AI agents (inherited from Tier 1)
│   └── chatmodes/          # Chat modes (inherited from Tier 1)
├── docs/                    # Documentation
│   ├── ai-integration/     # AI integration guides (inherited)
│   └── project/            # Project-specific documentation
├── compliance/              # Compliance tracking for this tier
│   ├── audits/             # Compliance audit results
│   ├── reports/            # Compliance reports
│   └── waivers/            # Exception/waiver requests
├── templates/               # Project templates (inherited + extensions)
└── projects/                # Active projects managed under this tier
```

## Governance

### Relationship to Tier 1 (CCPR Root)

- **Inheritance**: This repository inherits all base policies from CCPR Root
- **Extensions**: Project-specific policies documented in `docs/project/`
- **Sync Strategy**: Regular upstream merges from CCPR Root
- **Overrides**: Minimal; requires documented justification

### Compliance Requirements

All projects under this Tier 2 repository must:
1. ✅ Follow CCPR Root standards and guidelines
2. ✅ Document deviations with approved waivers
3. ✅ Maintain audit trail in `compliance/` directory
4. ✅ Regular compliance reviews (quarterly minimum)
5. ✅ Security scanning and vulnerability management

### Project Onboarding

New projects added to this tier must:
1. Complete the compliance checklist
2. Document architecture and design decisions
3. Establish CI/CD pipelines with required gates
4. Configure required GitHub branch protections
5. Assign compliance officers and reviewers

## Upstream Sync

To sync with CCPR Root (Tier 1):

```bash
# Add upstream if not already configured
git remote add upstream https://github.com/ekuris-repos/ccpr-root.git

# Fetch and merge updates
git fetch upstream
git merge upstream/main

# Review and resolve conflicts
git push origin main
```

## Projects Managed

| Project Name | Status | Compliance Score | Last Review |
|-------------|--------|------------------|-------------|
| _No projects yet_ | - | - | - |

## Contact

**Tier Owner**: TBD
**Compliance Officer**: TBD
**Security Contact**: TBD

## Related Resources

- [CCPR Root Repository](https://github.com/ekuris-repos/ccpr-root)
- [Compliance Guidelines](./docs/project/compliance-guidelines.md)
- [Project Onboarding Guide](./docs/project/onboarding.md)
