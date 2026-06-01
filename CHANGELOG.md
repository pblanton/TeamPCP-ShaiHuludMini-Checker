# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-06-01

### Added
- Initial release of Supply Chain Security Verification Toolkit
- Bash-based quick security verification script (`supply-chain-checker.sh`)
- Python-based advanced analysis script (`supply-chain-analyzer.py`)
- Detection for TeamPCP/Mini Shai-Hulud attack campaign
- Support for 13+ known malicious packages from May 2026 wave
- Claude Code and VSCode persistence hook detection
- Lockfile integrity analysis with git reference detection
- Optional dependency suspicious pattern detection
- CI/CD configuration scanning
- Git history and configuration tampering analysis
- npm audit integration
- SBOM (Software Bill of Materials) generation
- Batch project scanning capability
- GitHub Actions workflow example
- Comprehensive documentation and quick reference guide
- MIT License

### Features
- ✅ Detects known malicious packages
- ✅ Analyzes persistence mechanisms
- ✅ Scans for behavioral indicators
- ✅ Color-coded output with severity levels
- ✅ Generates security reports
- ✅ Integrates with existing tools (npm, git)
- ✅ Works on Linux/macOS
- ✅ No external dependencies (bash version)
- ✅ CI/CD pipeline friendly

### Known Limitations
- Python version capped at 1000 files for node_modules scanning (to avoid timeout)
- Pattern matching may have false positives on legitimate code
- Requires manual review of warnings
- Limited to npm ecosystem (PyPI/Composer threats not included)

## Future Releases

### [1.1.0] - Planned
- [ ] Support for Python package scanning (PyPI)
- [ ] Support for Composer package scanning
- [ ] JSON output format for integration with other tools
- [ ] Custom threat signature files
- [ ] Database of threat signatures for auto-updates
- [ ] HTML report generation

### [1.2.0] - Planned
- [ ] Graphical dashboard for scanning results
- [ ] Real-time monitoring mode
- [ ] Slack/Discord integration for alerts
- [ ] Terraform/CloudFormation scanning
- [ ] Container image scanning
- [ ] SBOM standardization (SPDX/CycloneDX)

### [2.0.0] - Planned
- [ ] Multi-language support
- [ ] Machine learning for anomaly detection
- [ ] Predictive threat analysis
- [ ] Supply chain visualization
- [ ] Automated remediation capabilities

---

## Threat Intelligence Updates

### May 19, 2026 - AntV Ecosystem Compromise
- Added detection for @antv/* packages
- Added detection for related packages: echarts-for-react, timeago.js, size-sensor, canvas-nest.js
- Total affected: 323+ packages, 16M+ weekly downloads
- Threat actor: TeamPCP (Mini Shai-Hulud campaign)
- Attack method: Compromised maintainer account, automated burst publish

### May 26, 2026 - Copycat Campaigns Emerge
- Confirmed 4 new packages with similar payloads
- Different threat actors copying TeamPCP tradecraft
- Suggests lower barrier to entry for copycat campaigns

## Maintenance Timeline

- **Weekly**: Monitor for new threats
- **Bi-weekly**: Update malicious package list
- **Monthly**: Test all scripts against latest npm/Python versions
- **Quarterly**: Security audit of toolkit itself
- **Annually**: Major version review and planning

## Version Support

| Version | Status | Support Until |
|---------|--------|---------------|
| 1.0.x   | Active | 2026-12-01   |
| 0.9.x   | Deprecated | 2026-09-01 |

## Contributors

See [CONTRIBUTORS.md](CONTRIBUTORS.md) for list of all contributors.

## References

- [TeamPCP Compromise - OpenSourceMalware.com](https://opensourcemalware.com/blog/teampcp-compromises-npm-maintainer-with-over-540-packages)
- [Snyk Analysis - Mini Shai-Hulud](https://snyk.io/blog/mini-shai-hulud-antv-npm-supply-chain-attack/)
- [Phoenix Security Report](https://phoenix.security/teampcp-mini-shai-hulud-npm-atool-maintainer-compromise-2026/)
- [Wiz Research - Infrastructure Analysis](https://www.wiz.io/blog/mini-shai-hulud-teampcp-hits-antv-supply-chain)

---

**Last Updated**: June 1, 2026
**Threat Status**: ACTIVE
**Maintenance**: Active
