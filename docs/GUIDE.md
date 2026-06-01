# Supply Chain Security Verification Guide

## Overview

This guide provides two complementary scripts to verify your npm projects against the **TeamPCP/Mini Shai-Hulud** supply chain attacks and similar threats.

- **supply-chain-checker.sh** - Comprehensive bash-based checks
- **supply-chain-analyzer.py** - Advanced Python-based analysis

## The Threat: TeamPCP/Mini Shai-Hulud Campaign

**Attack Timeline:** September 2025 - Present (May 2026)

**Scope:** 
- 323 affected packages (May 2026 AntV wave)
- 16+ million weekly downloads across affected packages
- 600+ versions published in automated bursts
- Multi-ecosystem (npm, PyPI, Composer)

**Attack Vector:**
- Compromised npm maintainer accounts
- Automated burst publishing of malicious versions
- Obfuscated Bun-runtime-based payloads
- Sophisticated persistence mechanisms

**Key Payload Features:**
1. CI/CD credential harvesting (GitHub Actions runners, etc.)
2. Environment variable and secret exfiltration
3. Persistence hooks in Claude Code (.claude/settings.json)
4. Persistence hooks in VSCode (.vscode/tasks.json)
5. Git configuration manipulation
6. Optional dependency injection with forged commit authorship
7. OIDC token abuse and SLSA provenance forgery

## Affected Packages (May 2026 Wave)

Primary targets:
- @antv/g2, @antv/g6, @antv/x6, @antv/l7, @antv/s2, @antv/f2, @antv/g, @antv/g2plot, @antv/graphin, @antv/data-set
- echarts-for-react
- timeago.js
- size-sensor
- canvas-nest.js
- atool (maintainer account)
- And 313+ additional packages

## Quick Start

### Option 1: Bash Script (Recommended for Quick Checks)

```bash
# Scan current project
./supply-chain-checker.sh

# Scan specific project directory
./supply-chain-checker.sh /path/to/project

# Pipe through less for detailed review
./supply-chain-checker.sh | less
```

**What it checks:**
- Known malicious packages in dependencies
- Lockfile integrity and suspicious git references
- Claude Code and VSCode persistence hooks
- Optional dependencies with git references
- Package version constraints and anomalies
- Node.js module suspicious patterns
- Git configuration tampering
- CI/CD configuration files
- Environment files with sensitive data
- Generates SBOM (Software Bill of Materials)

### Option 2: Python Script (Advanced Analysis)

```bash
# Scan current project with behavioral analysis
python3 ./supply-chain-analyzer.py

# Scan specific project
python3 ./supply-chain-analyzer.py /path/to/project
```

**What it checks:**
- Pattern matching for malicious signatures
- Deep JavaScript analysis in node_modules
- Lockfile registry analysis
- Persistence mechanism detection
- npm audit integration
- Git history analysis
- Behavioral indicators (eval, exfiltration patterns, etc.)

## Implementation Strategy

### For Large Codebases

Run both scripts - they catch different things:

```bash
# Step 1: Quick bash scan
cd /path/to/project && /path/to/supply-chain-checker.sh > scan_$(date +%Y%m%d).log

# Step 2: Deep Python analysis
python3 /path/to/supply-chain-analyzer.py /path/to/project

# Step 3: Review npm audit
npm audit --audit-level=moderate
```

### Batch Scanning Multiple Projects

```bash
#!/bin/bash
# scan_all_projects.sh

PROJECTS=(
    "~/projects/my-node-app"
    "~/projects/my-frontend"
    "~/projects/my-api"
    "~/projects/vulnerability-scanner"
)

for project in "${PROJECTS[@]}"; do
    echo "Scanning: $project"
    /path/to/supply-chain-checker.sh "$project" > "${project}/_security_scan.log"
    if [ $? -ne 0 ]; then
        echo "⚠ Issues found in $project"
    fi
done
```

### Automated CI/CD Integration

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
          curl -o supply-chain-checker.sh https://your-domain/supply-chain-checker.sh
          chmod +x supply-chain-checker.sh
          ./supply-chain-checker.sh
      
      - name: npm audit
        run: npm audit --audit-level=moderate
```

#### GitLab CI

```yaml
supply-chain-security:
  stage: test
  script:
    - curl -o supply-chain-checker.sh https://your-domain/supply-chain-checker.sh
    - chmod +x supply-chain-checker.sh
    - ./supply-chain-checker.sh
    - npm audit --audit-level=moderate
```

## Interpreting Results

### Critical Issues (Red) - ACTION REQUIRED

**Example:** "Found malicious package: @antv/g2"

**Response:**
```bash
# 1. Identify all usage
npm ls @antv/g2

# 2. Check in what versions it was used
grep '@antv/g2' package-lock.json | head -3

# 3. Uninstall immediately
npm uninstall @antv/g2

# 4. Clean and reinstall
rm -rf node_modules package-lock.json
npm ci

# 5. Check if package needs legitimate replacement
# Look for https://www.npmjs.com/package/@antv/g2 for clean versions
```

**Example:** "Found git references in optionalDependencies"

**Response:**
```bash
# Review package.json
cat package.json | grep -A 5 "optionalDependencies"

# Remove suspicious entries
# Edit package.json manually or:
npm uninstall --save-optional <package-name>

# Verify with:
grep -A 10 "optionalDependencies" package.json
```

**Example:** "Suspicious Claude Code configuration detected"

**Response:**
```bash
# Review the file
cat .claude/settings.json

# If suspicious, remove it
rm -rf .claude/settings.json

# Check for backups/other hooks
find . -name "settings.json" -o -name "tasks.json" | grep -E "(claude|vscode)"

# If in git, remove from history
git rm --cached .claude/settings.json
git commit -m "Remove compromised Claude Code settings"
```

### Warnings (Yellow) - REVIEW REQUIRED

**Example:** "Found potentially obfuscated JavaScript files"

**Response:**
```bash
# Identify the files
find node_modules -name "*.js" -type f -exec grep -l "bun" {} \; | head -5

# Review suspicious code
cat node_modules/<package>/index.js | head -50

# If legitimately using Bun.js (rare), document it
# If suspicious, remove the package entirely
npm uninstall <package>
```

**Example:** "High number of dependencies (850)"

**Response:**
```bash
# Analyze dependency tree
npm ls --depth=0

# Identify unnecessary deps
npm ls | grep "deduped"

# Consider:
npm prune
npm audit fix
npm update --save
```

### Info (Blue) - FYI

No action usually required, but consider:
- "Dependency count reasonable (42)" → Good baseline
- "No obvious malicious patterns in 500 scanned files" → Reassuring
- "npm audit passed" → Continue monitoring

## Automated Responses

### For Your Node.js Project

```bash
#!/bin/bash
# security-audit.sh - Run from project root

set -e

PROJECT_NAME=$(basename $(pwd))
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
LOG_FILE="_security_audit_${TIMESTAMP}.log"

echo "Starting security audit for $PROJECT_NAME..."
echo "Log: $LOG_FILE"

{
    echo "=== Supply Chain Security Check ==="
    /path/to/supply-chain-checker.sh .
    
    echo ""
    echo "=== Python Analysis ==="
    python3 /path/to/supply-chain-analyzer.py .
    
    echo ""
    echo "=== NPM Audit ==="
    npm audit --audit-level=moderate
    
    echo ""
    echo "=== Lockfile Validation ==="
    if [ -f "package-lock.json" ]; then
        if npm ci --audit > /dev/null 2>&1; then
            echo "✓ Lockfile valid and installs cleanly"
        else
            echo "✗ Lockfile installation failed"
            exit 1
        fi
    fi
    
} | tee "$LOG_FILE"

# Alert if critical issues found
if grep -q "\[ERROR\]" "$LOG_FILE"; then
    echo "⚠ Critical issues found - see $LOG_FILE"
    exit 1
fi

echo "✓ Security audit complete"
exit 0
```

## Prevention Strategies

### 1. Dependency Management

```bash
# Use exact versions (no ~ or ^)
npm install --save-exact package-name

# Or edit package.json:
{
  "dependencies": {
    "package-name": "1.2.3"  // Exact, not "^1.2.3"
  }
}

# Verify all are pinned
grep '".*": "[~^]' package.json
```

### 2. Installation Best Practices

```bash
# Always use npm ci in CI/CD (not npm install)
npm ci --audit

# Verify hashes (newer npm)
npm install --verify-hashes

# Check provenance
npm install --provenance
```

### 3. npm Account Security

```bash
# Enable 2FA for authentication only
npm profile enable-2fa auth-only

# For public packages, require 2FA for publishing
npm profile enable-2fa auth-and-writes

# Review recent activity
npm profile get
npm audit

# List packages you maintain
npm owner ls <package-name>
```

### 4. CI/CD Hardening

```yaml
# In GitHub Actions, use GITHUB_TOKEN with minimal permissions
permissions:
  contents: read
  packages: write  # Only if needed

# Mask sensitive output
- run: echo "::add-mask::${{ secrets.NPM_TOKEN }}"

# Use Node Security defaults
env:
  NODE_OPTIONS: --max-http-header-size=8192
```

### 5. Monitoring

```bash
# Set up daily scans
0 2 * * * /path/to/supply-chain-checker.sh ~/projects/myapp >> ~/audit.log

# Monitor published versions
npm profile get

# Subscribe to security advisories
npm subscribe to-advisories
```

## Detection: Red Flags

If you spot any of these, assume compromise and follow remediation:

✗ Package installed from git URL (especially orphan commits)
✗ .claude/settings.json with unusual content
✗ .vscode/tasks.json with shell evaluation (bash -c, eval)
✗ optionalDependencies pointing to git repos
✗ Sudden burst of package versions published
✗ package.json modified without your action
✗ lockfile with registry changes
✗ Unexpected environment variables in CI logs
✗ Performance degradation after dependency update
✗ Unusual network activity from build pipeline

## Recovery Procedure

If you find a compromise:

```bash
# 1. Isolate
git checkout HEAD~1  # Revert to last known good
npm ci  # Install from lock

# 2. Investigate
npm audit
npm ls <suspected-package>
git log -p -- package.json | head -50

# 3. Clean
npm uninstall <malicious-package>
rm -rf node_modules
npm ci

# 4. Verify
npm audit --audit-level=moderate
./supply-chain-checker.sh

# 5. Report
# If you published: npm deprecate <package>@<version> "security compromise"
# If third-party: Report to security@npmjs.com with details

# 6. Secure
npm profile enable-2fa auth-and-writes
npm audit fix  # Updates where safe
git push  # Clean package.json
```

## References

- [Snyk - Mini Shai-Hulud Blog](https://snyk.io/blog/mini-shai-hulud-antv-npm-supply-chain-attack/)
- [Phoenix Security Report](https://phoenix.security/teampcp-mini-shai-hulud-npm-atool-maintainer-compromise-2026/)
- [npm Security Best Practices](https://docs.npmjs.com/policies/security)
- [OpenSourceMalware.com](https://opensourcemalware.com/)

## Troubleshooting

**Q: Script says "npm not found"**
```bash
# Install Node.js
sudo apt-get install nodejs npm

# Or use nvm
curl https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash
nvm install node
```

**Q: Permission denied when running script**
```bash
chmod +x supply-chain-checker.sh
chmod +x supply-chain-analyzer.py
```

**Q: Script hangs on npm audit**
```bash
# Set timeout
timeout 60 npm audit

# Or in the script, use:
npm audit --timeout=60000
```

**Q: False positives on pattern matching**

The Python analyzer looks for common patterns. Review results manually:
```bash
# Check for legitimacy
cat node_modules/package-name/index.js | head -100
```

## Integration with Your Setup

### For Node.js Projects

Add to your CI pipeline:
```bash
# .gitlab-ci.yml or GitHub Actions
- ./supply-chain-checker.sh .
- python3 ./supply-chain-analyzer.py .
```

### For Python/Go Projects

Adapt for pip/poetry:
```bash
# Similar checks for Python packages
pip list --format=json > installed.json
# Verify against known compromises
```

## Long-term Monitoring

Set up persistent scanning:

```bash
# crontab -e
0 2 * * * /path/to/supply-chain-checker.sh ~/projects/my-node-app >> ~/logs/security.log
0 2 * * * /path/to/supply-chain-checker.sh ~/projects/my-frontend >> ~/logs/security.log
```

Or use system services:

```bash
# /etc/systemd/system/supply-chain-audit.service
[Unit]
Description=Supply Chain Security Audit
After=network.target

[Service]
Type=oneshot
User=youruser
ExecStart=/home/youruser/supply-chain-checker.sh /home/youruser/projects
StandardOutput=journal

[Install]
WantedBy=multi-user.target

# Enable: sudo systemctl enable supply-chain-audit.timer
```

---

**Last Updated:** June 2026
**Threat Level:** HIGH - Active campaign
**Review Frequency:** Weekly minimum, daily recommended for production projects
