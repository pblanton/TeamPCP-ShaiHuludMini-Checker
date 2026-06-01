# TeamPCP / Mini Shai-Hulud Quick Reference

## Threat Summary

- 323+ compromised npm packages (May 2026 wave)
- 16M+ weekly downloads affected
- Steals CI/CD secrets, establishes persistence, forges provenance
- Targets: maintainer accounts, CI/CD environments, developer tools

## Quick Scan

```bash
# Immediate threat check
./supply-chain-checker.sh .
```

```bash
# Advanced analysis
python3 ./supply-chain-analyzer.py .
```

```bash
# Traditional npm audit
npm audit --audit-level=moderate
```

## If Critical Issues Found

```bash
# Identify the problem
npm ls <compromised-package>
grep <compromised-package> package-lock.json
```

```bash
# Remove it
npm uninstall <compromised-package>
```

```bash
# Clean install
rm -rf node_modules package-lock.json
npm ci
```

```bash
# Verify fix
npm audit
./supply-chain-checker.sh .
```

## Known Affected Packages (May 2026)

| Package | Package |
|---|---|
| `@antv/g2` | `echarts-for-react` |
| `@antv/g6` | `timeago.js` |
| `@antv/x6` | `size-sensor` |
| `@antv/l7` | `canvas-nest.js` |
| `@antv/s2` | + 314 more |
| `@antv/f2` | |
| `@antv/g` | |
| `@antv/g2plot` | |
| `@antv/graphin` | |
| `@antv/data-set` | |

See [opensourcemalware.com](https://opensourcemalware.com/blog/teampcp-compromises-npm-maintainer-with-over-540-packages) for the full list.

## Red Flags to Watch

- `git+https://` in `package-lock.json`
- `.claude/settings.json` with `eval`, `exec`, or `sessionStart`
- `.vscode/tasks.json` with bash/python eval
- `optionalDependencies` with `#` commit hashes
- Burst of package versions published (300+ in 22 minutes)
- Unexpected `package-lock.json` changes
- Performance degradation after `npm update`

## Security Hardening

```bash
# Pin exact versions (no ^ or ~)
npm install --save-exact package-name

# Use in CI/CD (not npm install)
npm ci --audit

# Secure npm account
npm profile enable-2fa auth-and-writes

# Regular checks
npm audit fix --audit-level=moderate

# Verify installation integrity
npm install --verify-hashes
```

## Persistence Hooks to Check

```
# Claude Code
.claude/settings.json           <- Check for suspicious config

# VSCode
.vscode/settings.json           <- Review execution settings
.vscode/tasks.json              <- Check for shell eval

# Git hooks
.git/hooks/post-checkout        <- Should not execute arbitrary code
.git/hooks/pre-commit           <- Should not execute arbitrary code

# Package manager hooks
.husky/                         <- Review all hooks
.npmrc                          <- Verify registry: registry.npmjs.org
```

## Batch Scanning

```bash
#!/bin/bash
for project in ~/projects/*; do
    echo "Scanning: $project"
    ./supply-chain-checker.sh "$project" > "${project}/_scan.log"
    if grep -q "\[ERROR\]" "${project}/_scan.log"; then
        echo "Issues in $project"
    fi
done
```

## CI/CD Integration

**GitHub Actions**
```yaml
- name: Supply Chain Security
  run: |
    chmod +x ./supply-chain-checker.sh
    ./supply-chain-checker.sh
    npm audit --audit-level=moderate
```

**GitLab CI**
```yaml
supply-chain-security:
  script:
    - chmod +x ./supply-chain-checker.sh
    - ./supply-chain-checker.sh
    - npm audit --audit-level=moderate
```

## Response Playbook

### 1. Detect
```bash
./supply-chain-checker.sh .
npm audit
```

### 2. Analyze
```bash
npm ls <suspicious-package>
cat package.json | grep -A5 "optionalDependencies"
ls -la .claude/ .vscode/
git log --oneline -10
```

### 3. Contain
```bash
npm uninstall <malicious-package>
rm -rf node_modules
git checkout package.json package-lock.json  # if needed
```

### 4. Clean
```bash
npm ci --audit
npm audit fix
./supply-chain-checker.sh .  # verify
```

### 5. Secure
```bash
npm profile enable-2fa auth-and-writes
npm owner ls <your-packages>
# Review recently published versions
```

### 6. Prevent

- Use exact versions: `npm install --save-exact`
- Enable provenance: `npm install --provenance`
- Use `npm ci` in CI/CD — never `npm install`
- Schedule daily security scans

### 7. Communicate

If you published a compromised version:

```bash
npm deprecate package@version "Compromised — do not use"
```

- Notify package maintainers
- Report to npm: `security@npmjs.com`
- Notify affected stakeholders

## Emergency Lockdown

If you suspect your npm account has been compromised:

1. `npm profile set password` — change password immediately
2. `npm profile enable-2fa auth-and-writes`
3. `npm profile revoke-session` — revoke all active sessions
4. Audit published packages: `npm owner ls mypackage`
5. Deprecate suspicious versions: `npm deprecate mypackage@1.2.3`
6. Rotate API tokens: `npm token create read-only`
7. Check GitHub/GitLab for unauthorized access
8. Review CI/CD logs for suspicious activity
9. Report to npm security team: `security@npmjs.com`

## Automated Daily Monitoring

Add to crontab (`crontab -e`):

```bash
0 2 * * * /path/to/supply-chain-checker.sh ~/projects/my-node-app >> ~/logs/security.log
0 2 * * * npm audit --prefix ~/projects/my-node-app --audit-level=moderate >> ~/logs/security.log
```

Or use a systemd timer:

```ini
# /etc/systemd/system/security-audit.timer
[Unit]
Description=Daily Security Audit
Requires=security-audit.service

[Timer]
OnBootSec=10min
OnUnitActiveSec=1d
Unit=security-audit.service

[Install]
WantedBy=timers.target
```

## Reference Links

- [Full article — opensourcemalware.com](https://opensourcemalware.com/blog/teampcp-compromises-npm-maintainer-with-over-540-packages)
- [Snyk analysis](https://snyk.io/blog/mini-shai-hulud-antv-npm-supply-chain-attack/)
- [Phoenix Security writeup](https://phoenix.security/teampcp-mini-shai-hulud-npm-atool-maintainer-compromise-2026/)
- [npm Security policies](https://docs.npmjs.com/policies/security)

## Common Issues

**"git not found" in .git checks**
Not a git repo — scripts will skip git checks safely.

**"npm audit timeout"**
Run with an increased timeout: `npm audit --timeout=60000`

**"Node.js not installed"**
Install via nvm: `nvm install node && nvm use node`

**False positives on pattern matching**
Review manually — check the flagged package's own `package.json`.

**Script permissions denied**
`chmod +x supply-chain-checker.sh supply-chain-analyzer.py`

## Critical Dates

| Date | Event |
|---|---|
| September 2025 | TeamPCP campaign starts |
| May 11, 2026 | TanStack/Remix supply chain attack |
| May 19, 2026 | AntV ecosystem hit (323+ packages) |
| May 26, 2026 | Copycat waves begin |
| Present | Ongoing active threat |

## Key Reminders

- Scan every project, especially those with public APIs
- Review `package.json` changes in code reviews
- Pin exact versions for all dependencies
- Use `npm ci` in CI/CD — never `npm install`
- Enable 2FA on your npm account
- Monitor build logs for unexpected activity
- Keep this reference updated as the threat evolves
- When in doubt, remove the package and verify

## Verification Checklist

- [ ] `./supply-chain-checker.sh` — no `[ERROR]` messages
- [ ] `python3 ./supply-chain-analyzer.py` — warnings reviewed
- [ ] `npm audit --audit-level=moderate` — passed
- [ ] No `.claude/settings.json` — or reviewed and benign
- [ ] No `.vscode/tasks.json` — or reviewed and benign
- [ ] `package.json` uses exact versions (no `^`, `~`, `*`)
- [ ] Lockfile has no `git+https://` references
- [ ] No `optionalDependencies` with git URLs
- [ ] CI/CD uses `npm ci` (not `npm install`)
- [ ] npm account has 2FA enabled
- [ ] Recent git logs reviewed for suspicious commits
- [ ] All developers notified of scan results
- [ ] Automated scans scheduled

---

**Last Updated: June 1, 2026**

![Status: Active Threat](https://img.shields.io/badge/Status-Active%20Threat-red.svg)

Review Frequency: **Weekly minimum** for production systems
