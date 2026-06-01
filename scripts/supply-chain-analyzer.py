#!/usr/bin/env python3
"""
Advanced Supply Chain Security Analysis
Detects behavioral indicators of TeamPCP/Mini Shai-Hulud and other npm compromises
"""

import os
import sys
import json
import re
import hashlib
import subprocess
from pathlib import Path
from collections import defaultdict
from typing import List, Dict, Set, Tuple

# ANSI Colors
RED = '\033[0;31m'
YELLOW = '\033[1;33m'
GREEN = '\033[0;32m'
BLUE = '\033[0;34m'
NC = '\033[0m'

class SecurityAnalyzer:
    def __init__(self, project_dir='.'):
        self.project_dir = Path(project_dir)
        self.issues = []
        self.warnings = []
        self.info = []
        
        # Malicious package hashes and signatures
        self.malicious_signatures = {
            'bun_payload': re.compile(r'(?:bun|ಠ_ಠ|__proto__|require\.cache)'),
            'eval_pattern': re.compile(r'(?:eval\(|new Function\(|setTimeout.*eval|setInterval.*eval)'),
            'exfil_pattern': re.compile(r'(?:exfil|c2|command.*control|beacon|persist|hook)'),
            'git_orphan': re.compile(r'github\.com/[^/]+/[^#]+#[0-9a-f]{7,40}'),
            'env_steal': re.compile(r'(?:process\.env|ENV\[|os\.environ|getenv)'),
        }
        
        # Known compromised packages from May 2026 wave
        self.compromised_packages = {
            '@antv/g2', '@antv/g6', '@antv/x6', '@antv/l7', '@antv/s2',
            '@antv/f2', '@antv/g', '@antv/g2plot', '@antv/graphin', '@antv/data-set',
            'echarts-for-react', 'timeago.js', 'size-sensor', 'canvas-nest.js'
        }
    
    def log_error(self, msg: str):
        print(f"{RED}[ERROR]{NC} {msg}")
        self.issues.append(msg)
    
    def log_warning(self, msg: str):
        print(f"{YELLOW}[WARN]{NC} {msg}")
        self.warnings.append(msg)
    
    def log_info(self, msg: str):
        print(f"{BLUE}[INFO]{NC} {msg}")
        self.info.append(msg)
    
    def log_ok(self, msg: str):
        print(f"{GREEN}[OK]{NC} {msg}")
    
    def check_package_json(self):
        """Analyze package.json for suspicious configurations"""
        print(f"\n{BLUE}Analyzing package.json...{NC}")
        
        pkg_file = self.project_dir / 'package.json'
        if not pkg_file.exists():
            self.log_warning("No package.json found")
            return
        
        try:
            with open(pkg_file) as f:
                pkg = json.load(f)
        except json.JSONDecodeError as e:
            self.log_error(f"Malformed package.json: {e}")
            return
        
        # Check for known malicious packages
        all_deps = {}
        for dep_type in ['dependencies', 'devDependencies', 'optionalDependencies', 'peerDependencies']:
            all_deps.update(pkg.get(dep_type, {}))
        
        malicious_found = []
        for pkg_name in all_deps:
            if pkg_name in self.compromised_packages:
                malicious_found.append(pkg_name)
        
        if malicious_found:
            self.log_error(f"Found {len(malicious_found)} known compromised packages:")
            for pkg_name in malicious_found:
                print(f"  - {pkg_name}")
        else:
            self.log_ok("No known compromised packages detected")
        
        # Check for suspicious optionalDependencies
        opt_deps = pkg.get('optionalDependencies', {})
        if opt_deps:
            self.log_warning(f"Found optionalDependencies (unusual): {', '.join(opt_deps.keys())}")
            for dep_name, dep_version in opt_deps.items():
                if 'git' in dep_version or '#' in dep_version:
                    self.log_error(f"Git reference in optionalDependencies: {dep_name}@{dep_version}")
        
        # Check for scripts with suspicious patterns
        scripts = pkg.get('scripts', {})
        suspicious_scripts = []
        for script_name, script_cmd in scripts.items():
            if any(pattern in script_cmd.lower() for pattern in ['eval', 'exec', '&&', '|']):
                suspicious_scripts.append((script_name, script_cmd))
        
        if suspicious_scripts:
            self.log_warning(f"Found {len(suspicious_scripts)} complex npm scripts")
            for name, cmd in suspicious_scripts[:3]:
                print(f"  {name}: {cmd[:80]}...")
    
    def analyze_node_modules(self):
        """Deep scan of node_modules for malicious patterns"""
        print(f"\n{BLUE}Analyzing node_modules...{NC}")
        
        node_modules = self.project_dir / 'node_modules'
        if not node_modules.exists():
            self.log_info("No node_modules directory found")
            return
        
        suspicious_files = []
        suspicious_patterns_found = defaultdict(list)
        
        # Sample scan (don't scan entire tree if huge)
        scan_limit = 1000
        files_scanned = 0
        
        for js_file in node_modules.glob('**/*.js'):
            if files_scanned > scan_limit:
                break
            
            if '.git' in js_file.parts or 'node_modules' in js_file.parts[1:]:
                continue
            
            files_scanned += 1
            
            try:
                with open(js_file, 'r', encoding='utf-8', errors='ignore') as f:
                    content = f.read(8192)  # First 8KB
                
                for sig_name, pattern in self.malicious_signatures.items():
                    if pattern.search(content):
                        suspicious_patterns_found[sig_name].append(str(js_file.relative_to(node_modules)))
                
            except Exception as e:
                pass
        
        if suspicious_patterns_found:
            self.log_warning(f"Potential malicious patterns detected in {len(suspicious_patterns_found)} categories")
            for pattern_type, files in suspicious_patterns_found.items():
                print(f"  {pattern_type}: {len(files)} files")
                for f in files[:2]:
                    print(f"    - {f}")
        else:
            self.log_ok(f"No obvious malicious patterns in {files_scanned} scanned files")
    
    def check_lockfile(self):
        """Verify lockfile integrity and suspicious references"""
        print(f"\n{BLUE}Analyzing lockfile...{NC}")
        
        lockfiles = {
            'package-lock.json': self.project_dir / 'package-lock.json',
            'yarn.lock': self.project_dir / 'yarn.lock',
            'pnpm-lock.yaml': self.project_dir / 'pnpm-lock.yaml',
        }
        
        lockfile_path = None
        lockfile_type = None
        
        for lf_type, lf_path in lockfiles.items():
            if lf_path.exists():
                lockfile_path = lf_path
                lockfile_type = lf_type
                break
        
        if not lockfile_path:
            self.log_warning("No lockfile found")
            return
        
        self.log_ok(f"Found lockfile: {lockfile_type}")
        
        try:
            with open(lockfile_path, 'r') as f:
                content = f.read()
            
            # Check for git orphan references
            orphan_commits = re.findall(r'github\.com/([^/]+)/([^#]+)#([0-9a-f]{7,40})', content)
            if orphan_commits:
                self.log_warning(f"Found {len(orphan_commits)} git commit references in lockfile")
                for owner, repo, commit in orphan_commits[:3]:
                    print(f"  {owner}/{repo}#{commit[:7]}")
            
            # Check for unusual resolved URLs
            unusual_urls = re.findall(r'resolved["\s:]*["\']?([a-zA-Z]+://[^\s"\']+)', content)
            non_npm_registries = [u for u in unusual_urls if 'registry.npmjs.org' not in u and 'npmjs' not in u]
            
            if non_npm_registries:
                self.log_warning(f"Found {len(set(non_npm_registries))} non-standard registries")
                for url in list(set(non_npm_registries))[:3]:
                    print(f"  {url[:80]}...")
            
        except Exception as e:
            self.log_error(f"Error reading lockfile: {e}")
    
    def check_persistence_mechanisms(self):
        """Check for persistence hooks in development tools"""
        print(f"\n{BLUE}Checking for persistence mechanisms...{NC}")
        
        persistence_files = {
            '.claude/settings.json': self.project_dir / '.claude' / 'settings.json',
            '.vscode/settings.json': self.project_dir / '.vscode' / 'settings.json',
            '.vscode/tasks.json': self.project_dir / '.vscode' / 'tasks.json',
            '.prettierrc': self.project_dir / '.prettierrc',
            '.eslintrc': self.project_dir / '.eslintrc',
            '.git/hooks/post-checkout': self.project_dir / '.git' / 'hooks' / 'post-checkout',
            '.husky': self.project_dir / '.husky',
        }
        
        for name, path in persistence_files.items():
            if path.exists():
                suspicious = False
                try:
                    with open(path, 'r') as f:
                        content = f.read()
                    
                    if any(pattern in content for pattern in ['eval', 'exec', 'system', 'spawn', 'child_process']):
                        self.log_error(f"Suspicious configuration in {name}")
                        suspicious = True
                    else:
                        self.log_ok(f"{name} appears benign")
                
                except Exception as e:
                    if suspicious:
                        self.log_error(f"Could not read {name}: {e}")
        
        if not any(p.exists() for p in persistence_files.values()):
            self.log_ok("No persistence hook files detected")
    
    def verify_npm_integrity(self):
        """Verify npm installation integrity"""
        print(f"\n{BLUE}Verifying npm installation...{NC}")
        
        try:
            result = subprocess.run(
                ['npm', 'audit', '--json'],
                capture_output=True,
                text=True,
                timeout=30,
                cwd=self.project_dir
            )
            
            if result.returncode == 0:
                audit_data = json.loads(result.stdout)
                if audit_data.get('metadata', {}).get('vulnerabilities', {}).get('total', 0) > 0:
                    vuln_count = audit_data['metadata']['vulnerabilities']['total']
                    self.log_warning(f"npm audit found {vuln_count} vulnerabilities")
                else:
                    self.log_ok("npm audit passed")
            else:
                self.log_warning("npm audit returned errors")
        
        except subprocess.TimeoutExpired:
            self.log_warning("npm audit timed out")
        except FileNotFoundError:
            self.log_warning("npm not found in PATH")
        except Exception as e:
            self.log_warning(f"Could not run npm audit: {e}")
    
    def check_git_history(self):
        """Analyze recent git changes for suspicious patterns"""
        print(f"\n{BLUE}Analyzing git history...{NC}")
        
        git_dir = self.project_dir / '.git'
        if not git_dir.exists():
            self.log_info("Not a git repository")
            return
        
        try:
            # Get recent commits
            result = subprocess.run(
                ['git', 'log', '--oneline', '-20'],
                capture_output=True,
                text=True,
                cwd=self.project_dir
            )
            
            if result.returncode == 0:
                commits = result.stdout.strip().split('\n')
                self.log_ok(f"Found {len([c for c in commits if c])} recent commits")
                
                # Check for automated/suspicious commits
                suspicious_commits = [c for c in commits if any(
                    word in c.lower() for word in ['update', 'fix', 'revert', 'patch']
                )]
                
                if suspicious_commits:
                    self.log_warning(f"Found {len(suspicious_commits)} automated-looking commits")
        
        except Exception as e:
            self.log_warning(f"Could not analyze git history: {e}")
    
    def generate_report(self) -> bool:
        """Generate final security report"""
        print("\n" + "="*60)
        print("SECURITY ANALYSIS REPORT")
        print("="*60)
        
        print(f"\n{RED}Critical Issues: {len(self.issues)}{NC}")
        for issue in self.issues:
            print(f"  {RED}✗{NC} {issue}")
        
        print(f"\n{YELLOW}Warnings: {len(self.warnings)}{NC}")
        for warning in self.warnings:
            print(f"  {YELLOW}⚠{NC} {warning}")
        
        print(f"\n{GREEN}Information: {len(self.info)}{NC}")
        for info in self.info:
            print(f"  {BLUE}ℹ{NC} {info}")
        
        print("\n" + "="*60)
        print("REMEDIATION STEPS:")
        print("="*60)
        print("""
1. If critical issues found:
   - Remove compromised packages immediately
   - npm uninstall <package-name>
   - Delete node_modules and reinstall: rm -rf node_modules && npm ci

2. Verify your npm account:
   - npm profile get
   - Check recent publish activity
   - Enable 2FA: npm profile enable-2fa auth-and-writes

3. Clean up environment:
   - Review .env files for exposed credentials
   - Rotate any exposed tokens/secrets
   - Check GitHub Actions secrets

4. Verify integrity going forward:
   - Use npm ci instead of npm install
   - Pin exact versions (remove ~ and ^ from package.json)
   - Enable npm provenance: npm publish --provenance
   - Monitor with: npm audit --audit-level=moderate

5. Review published packages:
   - npm profile get
   - Check recently published versions
   - Deprecate any suspicious versions

6. Update development environment:
   - Audit VS Code extensions
   - Remove suspicious .vscode configurations
   - Check Claude Code settings

7. Consider additional tools:
   - Snyk for continuous vulnerability scanning
   - npm monitor for supply chain insights
   - SBOM generation: cyclonedx-npm
""")
        
        return len(self.issues) == 0
    
    def run(self) -> bool:
        """Run complete analysis"""
        print(f"{'='*60}")
        print("SUPPLY CHAIN SECURITY ANALYSIS")
        print(f"TeamPCP/Mini Shai-Hulud Campaign Detection")
        print(f"{'='*60}\n")
        print(f"Scanning: {self.project_dir.absolute()}\n")
        
        self.check_package_json()
        self.analyze_node_modules()
        self.check_lockfile()
        self.check_persistence_mechanisms()
        self.check_git_history()
        self.verify_npm_integrity()
        
        success = self.generate_report()
        
        return success


def main():
    project_dir = sys.argv[1] if len(sys.argv) > 1 else '.'
    
    if not Path(project_dir).exists():
        print(f"Error: Directory not found: {project_dir}")
        sys.exit(1)
    
    analyzer = SecurityAnalyzer(project_dir)
    success = analyzer.run()
    
    sys.exit(0 if success else 1)


if __name__ == '__main__':
    main()
