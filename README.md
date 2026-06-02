# Shai-Hulud Hunter

**Incident response toolkit for the TeamPCP/Mini Shai-Hulud npm supply chain attack campaign**

See... 
- [TeamPCP compromises NPM maintainer with over 540 packages](https://opensourcemalware.com/blog/teampcp-compromises-npm-maintainer-with-over-540-packages)
- [Hackers Compromise @antv Packages in Mini Shai-Hulud npm Attack Wave](https://cybersecuritynews.com/hackers-compromise-antv-packages/)
- [TeamPCP’s Five-Day Siege: How One Stolen Token Cascaded Across GitHub Actions, Checkmarx, VS Code Extensions, and npm](https://phoenix.security/teampcp-supply-chain-attack-trivy-checkmarx-github-actions-npm-canisterworm/)
- [Weaponizing the Protectors: TeamPCP’s Multi-Stage Supply Chain Attack on Security Infrastructure](https://unit42.paloaltonetworks.com/teampcp-supply-chain-attacks/)
- [TeamPCP Supply Chain Campaign](https://ramimac.me/teampcp/)
- [Mini Shai-Hulud Hits AntV: 300+ Malicious npm Packages Published via Compromised Maintainer Account](https://snyk.io/blog/mini-shai-hulud-antv-npm-supply-chain-attack/)

Detects compromised npm packages, persistence hooks, and malicious dependencies in your projects.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Bash](https://img.shields.io/badge/Bash-5.0+-green.svg)](https://www.gnu.org/software/bash/)
[![Python](https://img.shields.io/badge/Python-3.7+-blue.svg)](https://www.python.org/)
![Status: Active Threat](https://img.shields.io/badge/Status-Active%20Threat-red.svg)
![Campaign: May 2026](https://img.shields.io/badge/Campaign-May%202026-orange.svg)

## 🚨 Active Threat

**Your dependencies may be compromised right now.**

In May 2026, a threat actor group called **TeamPCP** (branded as the **Mini Shai-Hulud** campaign) compromised npm maintainer accounts and published **323+ malicious package versions** with **16+ million weekly downloads**. The attack targeted the popular @antv data visualization suite and hundreds of related packages.

### What Happened

On May 19, 2026, attackers gained access to npm maintainer accounts and used them to publish over 300 malicious versions across 323 packages in just 22 minutes. If your project uses any @antv packages or related dependencies, you may be affected.

**Full details:** [OpenSourceMalware.com - TeamPCP Compromises NPM Maintainer](https://opensourcemalware.com/blog/teampcp-compromises-npm-maintainer-with-over-540-packages)

### What the Attack Does

The malicious packages include sophisticated obfuscated payloads that:
- 🔓 Steal CI/CD secrets and GitHub tokens from build environments
- 📤 Exfiltrate credentials via fake telemetry endpoints
- 🔧 Establish persistence in your development environment (Claude Code, VSCode)
- 🔐 Forge package provenance signatures to evade detection
- 📝 Inject malicious optional dependencies into your lockfiles

This is **not** a theoretical vulnerability. This is an **active, ongoing campaign** targeting development teams and CI/CD systems.

## ⚡ Quick Test

Check if your project is affected right now:

```bash
git clone https://github.com/pblanton/TeamPCP-ShaiHuludMini-Checker.git
cd TeamPCP-ShaiHuludMini-Checker
make install
```

Then run the shell script to perform a quick check:

```
./scripts/supply-chain-checker.sh </path/to/your/project>
```

If it finds issues, **stop and read the remediation section below.**

## 🎯 What This Does

This toolkit provides two complementary scripts to scan your npm projects for signs of the TeamPCP attack:

**Bash Scanner** (`supply-chain-checker.sh`) - Quick verification
- Detects 323+ known compromised packages
- Finds persistence hooks in your development tools
- Scans lockfiles for malicious git references
- Analyzes CI/CD configuration risks
- **Runtime:** 2-5 seconds

**Python Analyzer** (`supply-chain-analyzer.py`) - Deep analysis  
- Advanced behavioral pattern matching
- Detects obfuscated malicious code
- Analyzes npm registry integration
- Git history and tampering detection
- **Runtime:** 5-15 seconds

**Use both together on critical projects.**

---

## 🚨 Am I Affected?

Check if your `package.json` or `package-lock.json` includes any of these packages:

### Confirmed Compromised (May 2026)

**@antv ecosystem** (Primary targets):
- @antv/g2, @antv/g6, @antv/x6, @antv/l7, @antv/s2, @antv/f2, @antv/g, @antv/g2plot, @antv/graphin, @antv/data-set

**Related packages**:
- echarts-for-react (~1.1M weekly downloads)
- timeago.js
- size-sensor  
- canvas-nest.js
- **Plus 313+ additional packages**

**Full list:** See [opensourcemalware.com article](https://opensourcemalware.com/blog/teampcp-compromises-npm-maintainer-with-over-540-packages)

If any of these are in your dependencies, **scan immediately using the tools below.**

---

## ⏱️ Quick Start (5 Minutes)

### Step 1: Clone This Repository

```bash
$ git clone https://github.com/pblanton/TeamPCP-ShaiHuludMini-Checker.git
$ cd TeamPCP-ShaiHuludMini-Checker
$ make install # set all file permissions and executability for scripts
```

### Step 2: Scan Your Project

``` shell
# Quick scan (2-5 seconds)
$ ./scripts/supply-chain-checker.sh </path/to/your/project>

# Deep analysis (5-15 seconds)  
$ python3 scripts/supply-chain-analyzer.py </path/to/your/project>
```

### Step 3: Check Results

**Red `[ERROR]` messages?** → Go to "Remediation" section below  
**Yellow `[WARN]` messages?** → Review the warnings carefully  
**All `[OK]`?** → You're likely safe (for now)

### Step 4: Setup Continuous Monitoring

```bash
# Run daily scans
make monitor-setup

# Or batch scan all projects
./examples/batch-scan.sh
```

**This takes 5 minutes and could save your project from compromise.**

---

## 🚨 Remediation: If Malicious Packages Found

If the scanner found `[ERROR]` messages, **act immediately:**

```bash
# 1. Identify what was found
npm ls @antv/g2  # (or whatever package was flagged)

# 2. Check when it was added
git log --all -p -- package.json | grep -A5 -B5 "@antv/g2"

# 3. Remove the malicious package
npm uninstall @antv/g2

# 4. Clean install from scratch
rm -rf node_modules package-lock.json
npm ci

# 5. Verify the fix
npm audit
./scripts/supply-chain-checker.sh .

# 6. Rotate any exposed credentials
# - Change npm account password
# - Revoke GitHub tokens used in CI
# - Rotate environment secrets
```

## 🔐 Important: Check Your Build Environment

The attack **specifically targets CI/CD systems** to steal credentials. Check for:

1. **GitHub Actions secrets** - Were they exposed in logs?
2. **CI/CD environment variables** - Especially npm tokens, GitHub tokens
3. **Build artifacts** - Were malicious versions deployed?
4. **Git history** - Were commits made by this attack?

If you suspect exposure:

```bash
# Rotate npm token
npm token revoke <token>

# Generate new npm token
npm token create

# Check GitHub for unauthorized access
# Settings → Security → Session log
```

---

## Usage Guide

### Single Project Scan

```bash
# Scan current directory
./scripts/supply-chain-checker.sh .

# Scan specific project
./scripts/supply-chain-checker.sh /path/to/project

# Capture output for review
./scripts/supply-chain-checker.sh . > security_scan_$(date +%Y%m%d).log
```

### Batch Scanning

```bash
#!/bin/bash
# Scan multiple projects
for project in ~/projects/*; do
    echo "Scanning: $project"
    ./scripts/supply-chain-checker.sh "$project"
done
```

### CI/CD Integration

#### GitHub Actions

```yaml
name: Supply Chain Security

on: [push, pull_request]

jobs:
  security:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-node@v3
        with:
          node-version: '18'
      
      - name: Run supply chain security check
        run: |
          chmod +x ./scripts/supply-chain-checker.sh
          ./scripts/supply-chain-checker.sh .
          npm audit --audit-level=moderate
```

#### GitLab CI

```yaml
supply-chain-security:
  stage: test
  script:
    - chmod +x ./scripts/supply-chain-checker.sh
    - ./scripts/supply-chain-checker.sh .
    - npm audit --audit-level=moderate
```

#### Generic CI/CD

```bash
#!/bin/bash
set -e

# Run security checks
chmod +x ./scripts/supply-chain-checker.sh
./scripts/supply-chain-checker.sh .

# Fail if critical issues
if [ $? -ne 0 ]; then
    echo "Security check failed"
    exit 1
fi

npm ci --audit
npm audit --audit-level=moderate
```



The following packages were confirmed compromised. **Remove immediately if found:**

### @antv Ecosystem (Primary Targets)
- @antv/g2
- @antv/g6
- @antv/x6
- @antv/l7
- @antv/s2
- @antv/f2
- @antv/g
- @antv/g2plot
- @antv/graphin
- @antv/data-set

### Related Packages
- echarts-for-react
- timeago.js
- size-sensor
- canvas-nest.js
- atool (maintainer account)

**Plus 309+ additional packages.** See [opensourcemalware.com](https://opensourcemalware.com/blog/teampcp-compromises-npm-maintainer-with-over-540-packages) for complete list.

## 🔍 What to Look For: Red Flags

### In Your Dependencies

```bash
# Check if you have any compromised packages
grep -E "@antv/|echarts-for-react|timeago|size-sensor|canvas-nest" package.json

# Check your lockfile for suspicious git references
grep "github.com.*#" package-lock.json
```

### In Your Development Environment

The attack persists through your development tools:

```bash
# Check for persistence hooks
ls -la .claude/settings.json          # Suspicious if it exists
ls -la .vscode/tasks.json            # Suspicious if it has exec commands
ls -la .git/hooks/                   # Review for suspicious scripts
```

### In Your Build Logs

Search your CI/CD logs for:
- Unexpected npm package installations
- Unusual environment variable access  
- New dependencies appearing after a certain date
- Exfiltration to unknown C2 servers

### In Your Git History

```bash
# Check for suspicious package.json changes
git log --all -p -- package.json | grep -A3 -B3 "@antv\|optional"

# Look for unauthorized commits
git log --all --format="%H %an %ae %s" | grep -v "your-name"
```

## Interpretation Guide

### Understanding Results

#### ✅ [OK] Messages
No action needed. Continue monitoring.

#### ⚠️ [WARN] Messages
Review findings. Usually safe but worth investigating:
```bash
# Example: Unusual dependency found
# Action: Verify the package is legitimate and necessary
npm view package-name
```

#### ❌ [ERROR] Messages
**IMMEDIATE ACTION REQUIRED.** Follow remediation steps:

```bash
# 1. Identify the issue
npm ls compromised-package

# 2. Remove it
npm uninstall compromised-package

# 3. Clean install
rm -rf node_modules package-lock.json
npm ci

# 4. Verify fix
npm audit
./scripts/supply-chain-checker.sh .
```

## Remediation Playbook

### If Malicious Package Found

```bash
# Step 1: Verify scope
npm ls @antv/g2              # Where is it used?
git log -p -- package.json   # When was it added?

# Step 2: Remove it
npm uninstall @antv/g2
npm install @antv/g2@<KNOWN_SAFE_VERSION>  # Or replacement

# Step 3: Clean install
rm -rf node_modules package-lock.json
npm ci

# Step 4: Rotate credentials
# - Change npm account password
# - Revoke GitHub tokens used in CI
# - Rotate any environment secrets

# Step 5: Verify
npm audit
./scripts/supply-chain-checker.sh .
```

### If Your Account Was Compromised

```bash
# 1. Change password immediately
npm profile set password

# 2. Enable 2FA
npm profile enable-2fa auth-and-writes

# 3. Revoke sessions
npm profile revoke-session

# 4. Audit published packages
npm owner ls your-package

# 5. Deprecate suspicious versions
npm deprecate your-package@1.2.3 "security compromise"

# 6. Report to npm
# Email: security@npmjs.com
# Include: timeline, affected versions, remediation steps
```

## Continuous Monitoring

### Daily Scans

Add to crontab:
```bash
0 2 * * * /path/to/scripts/supply-chain-checker.sh ~/projects >> ~/logs/security.log 2>&1
```

### Automated Slack Alerts

```bash
#!/bin/bash
REPORT=$(./scripts/supply-chain-checker.sh .)

if echo "$REPORT" | grep -q "\[ERROR\]"; then
    curl -X POST -H 'Content-type: application/json' \
        --data "{'text':'⚠️ Security Alert: Supply Chain Issues Found'}" \
        YOUR_SLACK_WEBHOOK
fi
```

### GitHub Actions Scheduled Scan

```yaml
name: Weekly Supply Chain Audit

on:
  schedule:
    - cron: '0 2 * * 0'  # Weekly Sunday 2 AM

jobs:
  audit:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - run: |
          chmod +x ./scripts/supply-chain-checker.sh
          ./scripts/supply-chain-checker.sh . | tee audit.log
      
      - uses: actions/upload-artifact@v3
        if: always()
        with:
          name: security-audit
          path: audit.log
```

## Advanced Usage

### Pattern Customization

Edit the malicious package list in scripts:

```bash
# In supply-chain-checker.sh
MALICIOUS_PACKAGES=(
    "@antv/g2"
    "your-custom-malicious-package"
    # Add more as needed
)
```

### Integration with Other Tools

```bash
# Combine with npm audit
npm audit --json | jq '.metadata.vulnerabilities'

# Combine with Snyk
snyk test --json | jq '.vulnerabilities'

# Create comprehensive report
./scripts/supply-chain-checker.sh . && \
npm audit --json > audit.json && \
snyk test --json > snyk.json
```

## Performance Considerations

- **Bash Script**: Completes in 2-5 seconds for typical projects
- **Python Script**: Scans node_modules (capped at 1000 files) in 5-15 seconds
- **npm audit**: Can take 30+ seconds depending on project size

### For Large Projects

```bash
# Skip slow node_modules scan
python3 scripts/supply-chain-analyzer.py . | grep -E "ERROR|package.json"

# Use timeout if concerned
timeout 60 npm audit
```

## Troubleshooting

### Issue: "npm not found"
```bash
# Install Node.js
# macOS: brew install node
# Ubuntu: sudo apt-get install nodejs npm
# Or use NVM: https://github.com/nvm-sh/nvm
```

### Issue: "Permission denied"
```bash
chmod +x scripts/*.sh scripts/*.py
```

### Issue: Script hangs on npm audit
```bash
# Set timeout
timeout 60 npm audit --timeout=60000
```

### Issue: False positives on pattern matching
```bash
# Manually verify suspicious files
cat node_modules/<package>/index.js | head -50

# Legitimate packages might trigger warnings
# Review and document as safe
```

## Security Best Practices

### Dependency Management

1. **Pin exact versions**
   ```json
   {
     "dependencies": {
       "package": "1.2.3"
     }
   }
   ```

2. **Use npm ci in CI/CD** (not `npm install`)
   ```bash
   npm ci --audit
   ```

3. **Enable npm 2FA**
   ```bash
   npm profile enable-2fa auth-and-writes
   ```

4. **Regular audits**
   ```bash
   npm audit --audit-level=moderate
   ```

5. **Verify installation integrity**
   ```bash
   npm install --verify-hashes
   ```

## Contributing

Contributions welcome! Please:

1. Test changes thoroughly
2. Update documentation
3. Add new threat signatures with references
4. Submit PR with clear description

## 📚 References & Further Reading

### Primary Investigation

Start here if you want to understand the full threat:

- **[OpenSourceMalware.com - TeamPCP Compromises NPM Maintainer](https://opensourcemalware.com/blog/teampcp-compromises-npm-maintainer-with-over-540-packages)** ← Complete incident analysis
- [Snyk Blog - Mini Shai-Hulud AntV Analysis](https://snyk.io/blog/mini-shai-hulud-antv-npm-supply-chain-attack/)
- [Phoenix Security - TeamPCP Campaign Report](https://phoenix.security/teampcp-mini-shai-hulud-npm-atool-maintainer-compromise-2026/)
- [Wiz Research - Infrastructure Analysis](https://www.wiz.io/blog/mini-shai-hulud-teampcp-hits-antv-supply-chain)

### Defense & Best Practices

- [npm Security Best Practices](https://docs.npmjs.com/policies/security)
- [SLSA Framework - Supply Chain Levels for Software Artifacts](https://slsa.dev/)
- [Sigstore - Artifact Signing & Verification](https://www.sigstore.dev/)

## 📊 Campaign: Mini Shai-Hulud

This toolkit specifically targets the **Mini Shai-Hulud** supply chain attack campaign attributed to **TeamPCP**.

### Campaign Timeline

| Date | Event | Impact |
|------|-------|--------|
| Sept 2025 | Campaign begins | Initial attacks on multiple ecosystems |
| May 11, 2026 | TanStack/Remix attack | OpenAI, Mistral AI employees affected |
| May 19, 2026 | **AntV ecosystem hit** | 323+ packages, 16M+ weekly downloads |
| May 26, 2026 | Copycat campaigns | Other threat actors copy the playbook |
| June 2026 | **This toolkit released** | Community defense response |

### Why It's Called Shai-Hulud?

The attackers themselves chose this theme. They stored exfiltrated data in public GitHub repositories with Dune-themed descriptions containing the reversed message "Shai-Hulud: Here We Go Again." This toolkit uses that same reference as a defiant symbol: **We're hunting the hunters.**

### The Attacker Profile

- **Name**: TeamPCP
- **Motivation**: Financial (extortion + credential theft)
- **Sophistication**: Extremely high
- **Targets**: Development teams, CI/CD systems, enterprises
- **Stolen Assets**: Source code, credentials, build secrets
- **Ransom**: Reportedly $25,000+ per incident

This is not a one-time attack. **TeamPCP is still active and targeting projects.**

---

## Support

- 📖 See `docs/GUIDE.md` for comprehensive documentation
- 💡 See `docs/QUICK_REFERENCE.txt` for quick lookups
- 🔍 See `examples/` for usage scenarios

## License

MIT License - See [LICENSE](LICENSE) file for details

## ⚠️ Important Disclaimers

**This is an incident response toolkit for a specific, ongoing threat.**

- No tool is 100% accurate - **always verify findings manually**
- This toolkit covers the May 2026 attacks - newer campaigns may not be detected
- If you find evidence of compromise, follow your organization's incident response procedures
- Report serious vulnerabilities to your npm maintainers immediately
- Contact [npm Security](security@npmjs.com) if you find malicious packages

## 🆘 If You Think You're Compromised

1. **Do NOT panic** - This is recoverable
2. **Stop production deployments** of affected packages
3. **Isolate** - Revert to last known good version
4. **Rotate credentials** - npm tokens, GitHub tokens, secrets
5. **Investigate** - Use this toolkit to understand scope
6. **Report** - Contact npm security and your organization
7. **Recover** - Clean install, rebuild, redeploy

See the **Remediation** section above for step-by-step instructions.

## 📞 Community & Support

- **Found a bug?** - [Open an issue](../../issues)
- **Have questions?** - [Start a discussion](../../discussions)  
- **Found a new compromised package?** - Submit a PR with the package name
- **Security vulnerability in this toolkit?** - [Security advisory](../../security/advisories/new)

---

## 📄 License

MIT License - This toolkit is open source and free to use.

---

**Status**: Active Threat | **Last Updated**: June 2026 | **Campaign**: TeamPCP/Mini Shai-Hulud

**You are not alone in this. The open source community is fighting back.** 🛡️

---

## Star History

<a href="https://www.star-history.com/?repos=pblanton%2FTeamPCP-ShaiHuludMini-Checker&type=date&legend=top-left">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/chart?repos=pblanton/TeamPCP-ShaiHuludMini-Checker&type=date&theme=dark&legend=top-left" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/chart?repos=pblanton/TeamPCP-ShaiHuludMini-Checker&type=date&legend=top-left" />
   <img alt="Star History Chart" src="https://api.star-history.com/chart?repos=pblanton/TeamPCP-ShaiHuludMini-Checker&type=date&legend=top-left" />
 </picture>
</a>
