# Repository Contents Guide

## Directory Structure

```
supply-chain-security/
├── README.md                          # Main documentation (START HERE)
├── LICENSE                            # MIT License
├── Makefile                           # Convenient commands
├── CHANGELOG.md                       # Version history & threat updates
├── CONTRIBUTING.md                    # Contribution guidelines
├── .gitignore                         # Git configuration
│
├── scripts/
│   ├── supply-chain-checker.sh       # Quick bash security verification (14KB)
│   └── supply-chain-analyzer.py      # Advanced Python analysis (15KB)
│
├── docs/
│   ├── GUIDE.md                      # Comprehensive usage guide
│   └── QUICK_REFERENCE.txt           # One-page cheat sheet
│
├── examples/
│   ├── batch-scan.sh                 # Batch scanning multiple projects
│   └── daily-monitor.sh              # Automated daily monitoring
│
└── .github/
    └── workflows/
        └── security-check.yml        # GitHub Actions workflow
```

## File Descriptions

### Root Level

#### README.md (15KB)
**Purpose**: Main project documentation
**Contains**: 
- Project overview
- Quick start guide
- Feature summary
- Installation instructions
- Usage examples
- Affected packages list
- Detection guide
- References and links

**Start here** if you're new to the project.

#### LICENSE (1KB)
MIT Open Source License - permissive license allowing free use with attribution.

#### Makefile (6KB)
Convenient command shortcuts for common tasks:
```bash
make install           # Setup scripts
make test-scan         # Run security scan
make docs              # Show documentation
make batch-scan        # Scan multiple projects
make monitor-setup     # Setup daily monitoring
```

See `make help` for all available commands.

#### CHANGELOG.md (4KB)
Version history and threat intelligence updates:
- v1.0.0 - Initial release (June 2026)
- Threat timeline (September 2025 - present)
- Future planned features
- Maintenance schedule

#### CONTRIBUTING.md (5KB)
Guidelines for contributing:
- How to report issues
- Adding new threat signatures
- Development workflow
- Code review process
- Code of conduct

#### .gitignore
Git configuration to exclude:
- Log files and scan results
- IDE configurations
- Build artifacts
- Node modules
- Environment secrets

### scripts/ Directory (32KB)

#### supply-chain-checker.sh (14KB)
**Language**: Bash
**Dependencies**: Minimal (standard Unix utilities)
**Runtime**: 2-5 seconds

Quick security verification script that detects:
- ✅ Known malicious packages (13 from May 2026 wave)
- ✅ Persistence hooks (Claude Code, VSCode, git)
- ✅ Lockfile integrity issues
- ✅ Suspicious optional dependencies
- ✅ CI/CD configuration risks
- ✅ Environment variable exposure
- ✅ Git configuration tampering
- ✅ Package count anomalies
- ✅ SBOM generation

**Usage**:
```bash
./scripts/supply-chain-checker.sh /path/to/project
```

#### supply-chain-analyzer.py (15KB)
**Language**: Python 3.7+
**Dependencies**: None (standard library only)
**Runtime**: 5-15 seconds

Advanced analysis with behavioral signatures:
- Pattern matching for obfuscated payloads
- Deep node_modules scanning (capped at 1000 files)
- npm audit integration
- Git history analysis
- Persistence mechanism detection
- Registry analysis
- Detailed reporting with recommendations

**Usage**:
```bash
python3 ./scripts/supply-chain-analyzer.py /path/to/project
```

### docs/ Directory (21KB)

#### GUIDE.md (13KB)
**Comprehensive documentation** covering:
- Threat overview and timeline
- Affected packages list
- Quick start instructions
- Implementation strategies (single/batch/CI-CD)
- Result interpretation guide
- Automated response procedures
- Prevention strategies
- Recovery playbooks
- Troubleshooting section
- Integration examples
- Long-term monitoring setup
- References and links

**Use this when you need detailed explanations.**

#### QUICK_REFERENCE.txt (8KB)
**One-page quick lookup** with:
- Threat summary
- Quick scan commands
- Red flags checklist
- Known affected packages
- Hardening commands
- Batch scanning template
- CI/CD integration snippets
- Response playbook
- Emergency lockdown steps
- Common issues and solutions

**Use this for quick answers during incidents.**

### examples/ Directory (8KB)

#### batch-scan.sh (3.6KB)
**Purpose**: Batch scanning multiple projects
**Usage**:
```bash
chmod +x examples/batch-scan.sh
./examples/batch-scan.sh
```

**Features**:
- Scans multiple projects
- Generates consolidated report
- Color-coded output
- Logs to file with timestamp
- Summary statistics
- Error handling

**Customize**: Edit `PROJECTS` array at top of script with your project paths.

#### daily-monitor.sh (4.1KB)
**Purpose**: Automated daily security monitoring
**Usage**:
```bash
# Add to crontab (runs at 2 AM daily)
0 2 * * * /path/to/examples/daily-monitor.sh
```

**Features**:
- Scans projects on schedule
- Slack notifications on issues
- Email alerts
- Detailed logging
- Error detection
- Failure reporting
- Exit code indicates status

**Configure**: Set `SLACK_WEBHOOK` and `EMAIL_ALERT` environment variables.

### .github/workflows/ Directory (2KB)

#### security-check.yml
**Purpose**: GitHub Actions continuous integration workflow
**Triggers**:
- On push to main/develop
- On pull requests
- Scheduled daily at 2 AM UTC

**Actions**:
- Runs both security scripts
- Executes npm audit
- Creates artifacts with results
- Comments on PRs with summary
- Fails build if critical issues found

**Usage**: Automatically activated when code is pushed to GitHub.

## Size Summary

| Component | Size | Type |
|-----------|------|------|
| supply-chain-checker.sh | 14KB | Bash script |
| supply-chain-analyzer.py | 15KB | Python script |
| GUIDE.md | 13KB | Documentation |
| QUICK_REFERENCE.txt | 8KB | Documentation |
| batch-scan.sh | 3.6KB | Example |
| daily-monitor.sh | 4.1KB | Example |
| Supporting files | 25KB | Configs, docs |
| **Total** | **83KB** | **Entire repo** |

## Dependencies

### Minimum Requirements
- Bash 4.0+ (for supply-chain-checker.sh)
- Python 3.7+ (for supply-chain-analyzer.py)
- Standard Unix utilities (grep, sed, find, etc.)

### Optional
- npm (for npm audit integration)
- git (for git analysis features)
- curl (for Slack notifications)

### Not Required
- Docker
- Cloud resources
- External APIs
- Paid services

## Getting Started

### Step 1: Clone Repository
```bash
git clone https://github.com/yourusername/supply-chain-security.git
cd supply-chain-security
```

### Step 2: Install
```bash
make install
```

### Step 3: Read Documentation
```bash
make docs           # Show documentation overview
less docs/GUIDE.md  # Full guide
less docs/QUICK_REFERENCE.md  # Quick lookup
```

### Step 4: Run First Scan
```bash
make test-scan      # Scans current directory
# or
./scripts/supply-chain-checker.sh /path/to/project
```

### Step 5: Setup Continuous Monitoring
```bash
make monitor-setup  # Instructions for daily scans
```

## Common Use Cases

### Single Project Verification
```bash
./scripts/supply-chain-checker.sh ~/my-project
```

### Batch Multiple Projects
```bash
./examples/batch-scan.sh
```

### Daily Automated Monitoring
```bash
examples/daily-monitor.sh  # Run via cron
```

### CI/CD Integration
```bash
# GitHub Actions: Automatic
# GitLab CI: make setup-gitlab
# Other CI: Copy scripts/supply-chain-checker.sh to pipeline
```

### Quick Reference Lookup
```bash
less docs/QUICK_REFERENCE.md
```

## File Permissions

All scripts are executable after `make install`:
- `scripts/supply-chain-checker.sh` → 755
- `scripts/supply-chain-analyzer.py` → 755
- `examples/*.sh` → 755

## Git Configuration

The `.gitignore` file excludes:
- Scan results and logs
- IDE configurations
- Environment secrets
- Build artifacts
- Temporary files

## License Information

All files in this repository are licensed under the MIT License:
- Permissive open source license
- Commercial use allowed
- Modification allowed
- Distribution allowed
- Must include license and copyright notice

See `LICENSE` file for full text.

## Customization Points

### Add New Threat Signatures
Edit these files to add newly discovered malicious packages:
- `scripts/supply-chain-checker.sh` - `MALICIOUS_PACKAGES` array
- `scripts/supply-chain-analyzer.py` - `self.compromised_packages` set

### Modify Scan Projects
Edit `examples/batch-scan.sh`:
- Update `PROJECTS` array with your project paths

### Configure Monitoring
Edit `examples/daily-monitor.sh`:
- Set `SLACK_WEBHOOK` and `EMAIL_ALERT` environment variables
- Modify `MONITOR_PROJECTS` array

### Adjust CI/CD
Edit `.github/workflows/security-check.yml` for GitHub Actions:
- Change trigger conditions
- Modify notification settings
- Adjust alert thresholds

## Update Strategy

Threat landscape changes frequently. Stay current:

1. **Check CHANGELOG.md** monthly for updates
2. **Review new threats** from OpenSourceMalware.com
3. **Add new signatures** to scripts as needed
4. **Test updates** before deploying to production
5. **Share discoveries** via pull requests

## Support & Contribution

- 📖 Documentation: See `docs/` folder
- 🐛 Issues: GitHub Issues tab
- 💡 Suggestions: GitHub Discussions
- 🔒 Security: GitHub Security Advisories
- 📝 Contributing: See `CONTRIBUTING.md`

## Maintenance Status

- **Status**: Active development
- **Last Updated**: June 1, 2026
- **Threat Level**: ACTIVE (TeamPCP campaign ongoing)
- **Update Frequency**: Weekly threat intel, monthly feature updates
- **Support**: Community-driven

---

**For detailed usage information, see `docs/GUIDE.md`**

**For quick answers, see `docs/QUICK_REFERENCE.txt`**

**To get started, run `make help`**
