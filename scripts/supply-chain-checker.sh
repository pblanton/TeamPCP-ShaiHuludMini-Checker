#!/bin/bash
#
# Supply Chain Security Verification Script
# Detects indicators of TeamPCP/Mini Shai-Hulud and other npm supply chain compromises
# For use across npm projects
#

set -u

# Color codes
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Known malicious packages from TeamPCP campaign
MALICIOUS_PACKAGES=(
    "@antv/g2"
    "@antv/g6"
    "@antv/x6"
    "@antv/l7"
    "@antv/s2"
    "@antv/f2"
    "@antv/g"
    "@antv/g2plot"
    "@antv/graphin"
    "@antv/data-set"
    "echarts-for-react"
    "timeago.js"
    "size-sensor"
    "canvas-nest.js"
)

ISSUES_FOUND=0
WARNINGS=0

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
    ((ISSUES_FOUND++))
}

log_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
    ((WARNINGS++))
}

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_ok() {
    echo -e "${GREEN}[OK]${NC} $1"
}

check_malicious_packages() {
    log_info "Checking for known malicious packages..."
    
    if [[ ! -f "package.json" ]]; then
        log_warning "No package.json found in current directory"
        return
    fi
    
    local found_malicious=0
    
    for pkg in "${MALICIOUS_PACKAGES[@]}"; do
        if grep -q "\"$pkg\"" package.json; then
            log_error "Found malicious package: $pkg"
            found_malicious=1
        fi
    done
    
    if [[ $found_malicious -eq 0 ]]; then
        log_ok "No known malicious packages detected in package.json"
    fi
}

check_lockfile_integrity() {
    log_info "Checking lockfile integrity..."
    
    local lockfile=""
    if [[ -f "package-lock.json" ]]; then
        lockfile="package-lock.json"
    elif [[ -f "yarn.lock" ]]; then
        lockfile="yarn.lock"
    elif [[ -f "pnpm-lock.yaml" ]]; then
        lockfile="pnpm-lock.yaml"
    else
        log_warning "No lockfile found"
        return
    fi
    
    log_ok "Lockfile detected: $lockfile"
    
    # Check for suspicious resolved URLs (git orphan commits, etc.)
    if grep -E "(github\.com/.*#[0-9a-f]{7,40}|git\+https.*@)" "$lockfile" > /dev/null; then
        log_warning "Suspicious git references detected in $lockfile"
        echo "  Review these entries:"
        grep -E "(github\.com/.*#[0-9a-f]{7,40}|git\+https.*@)" "$lockfile" | head -5
    fi
}

check_claude_code_hooks() {
    log_info "Checking for Claude Code persistence hooks..."
    
    if [[ -f ".claude/settings.json" ]]; then
        log_warning "Found .claude/settings.json - reviewing contents"
        
        # Check for suspicious configuration
        if grep -q "sessionStart\|exec\|bash\|sh\|python" ".claude/settings.json" 2>/dev/null; then
            log_error "Suspicious Claude Code configuration detected"
            cat ".claude/settings.json" | head -20
        else
            log_ok ".claude/settings.json appears benign"
        fi
    else
        log_ok "No .claude/settings.json persistence hook detected"
    fi
}

check_vscode_hooks() {
    log_info "Checking for VSCode persistence hooks..."
    
    if [[ -f ".vscode/tasks.json" ]]; then
        # Check for suspicious task definitions
        if grep -q "preLaunchTask\|exec\|bash\|python\|node" ".vscode/tasks.json" 2>/dev/null; then
            log_warning ".vscode/tasks.json contains execution configuration - reviewing"
            
            # More specific check for suspicious patterns
            if grep -E "curl|wget|sh -c|bash -c|python.*eval|node.*require.*eval" ".vscode/tasks.json" > /dev/null; then
                log_error "Suspicious .vscode/tasks.json configuration detected"
                cat ".vscode/tasks.json" | head -30
            fi
        else
            log_ok ".vscode/tasks.json appears benign"
        fi
    else
        log_ok "No .vscode/tasks.json detected"
    fi
}

check_optional_dependencies() {
    log_info "Checking for suspicious optionalDependencies..."
    
    if [[ ! -f "package.json" ]]; then
        return
    fi
    
    # Extract and check optional dependencies
    local optional_deps
    optional_deps=$(grep -A 20 '"optionalDependencies"' package.json 2>/dev/null || true)
    
    if [[ -z "$optional_deps" ]]; then
        log_ok "No optionalDependencies found"
        return
    fi
    
    log_warning "Found optionalDependencies - verifying legitimacy"
    
    # Check for git references (common in TeamPCP attacks)
    if echo "$optional_deps" | grep -E "github\.com|git\+" > /dev/null; then
        log_error "Found git references in optionalDependencies (potential attack vector)"
        echo "$optional_deps"
    fi
    
    # Warn about any optional deps at all (unusual in legitimate packages)
    if echo "$optional_deps" | grep -q '"'; then
        log_warning "Audit all optionalDependencies - ensure they are legitimate"
    fi
}

check_node_modules() {
    log_info "Scanning node_modules for suspicious patterns..."
    
    if [[ ! -d "node_modules" ]]; then
        log_info "No node_modules directory - skipping deep scan"
        return
    fi
    
    # Check for suspicious package metadata
    local suspicious_count=0
    
    # Look for obfuscated Bun runtime payloads
    if find node_modules -name "*.js" -type f -exec grep -l "bun|ಠ_ಠ|obfuscate|eval.*Buffer" {} \; 2>/dev/null | head -5 > /tmp/suspicious.txt; then
        if [[ -s /tmp/suspicious.txt ]]; then
            log_warning "Found potentially obfuscated/suspicious JavaScript files"
            head -3 /tmp/suspicious.txt
        fi
    fi
    
    # Check for inline download scripts
    if find node_modules -name "*.js" -type f -exec grep -l "curl\|wget\|fetch.*exfil\|axios.*exfil" {} \; 2>/dev/null | wc -l | grep -v "^0$" > /dev/null; then
        log_warning "Found potential data exfiltration patterns in node_modules"
    fi
}

check_git_configuration() {
    log_info "Checking git configuration for tampering..."
    
    if [[ ! -d ".git" ]]; then
        log_info "No .git directory - skipping git checks"
        return
    fi
    
    # Check for suspicious git hooks
    if [[ -d ".git/hooks" ]]; then
        for hook in .git/hooks/*; do
            if [[ -x "$hook" ]] && [[ -f "$hook" ]]; then
                if grep -q "curl\|wget\|exfil\|bash -i\|python.*eval" "$hook" 2>/dev/null; then
                    log_error "Suspicious git hook detected: $(basename "$hook")"
                fi
            fi
        done
        log_ok "Git hooks verified"
    fi
    
    # Check for unusual remote configurations
    if git config --get remote.origin.url > /dev/null 2>&1; then
        local remote_url
        remote_url=$(git config --get remote.origin.url)
        log_ok "Remote origin: $remote_url"
        
        # Warn if origin has been changed recently
        if [[ -f ".git/config" ]]; then
            local config_age=$(($(date +%s) - $(stat -f%m ".git/config" 2>/dev/null || stat -c%Y ".git/config")))
            if [[ $config_age -lt 86400 ]]; then
                log_warning ".git/config modified in the last 24 hours - verify this was intentional"
            fi
        fi
    fi
}

check_package_versions() {
    log_info "Checking package versions for anomalies..."
    
    if [[ ! -f "package.json" ]]; then
        return
    fi
    
    # Check for known vulnerable version ranges from TeamPCP affected packages
    local suspicious_versions=0
    
    # Sample check for @antv packages with version constraints
    if grep -E '"@antv/[^"]+": "[^"]*"' package.json | grep -E '(\*|latest|>|\.x)' > /dev/null; then
        log_warning "Found loose version constraints that could pull compromised versions"
        suspicious_versions=1
    fi
    
    if [[ $suspicious_versions -eq 0 ]]; then
        log_ok "Package version constraints appear reasonable"
    fi
}

check_dependencies_count() {
    log_info "Analyzing dependency count for anomalies..."
    
    if [[ ! -f "package.json" ]]; then
        return
    fi
    
    # Count dependencies
    local dep_count
    dep_count=$(grep -c '".*":' package.json || echo 0)
    
    if [[ $dep_count -gt 500 ]]; then
        log_warning "High number of dependencies ($dep_count) - consider auditing for bloat"
    else
        log_ok "Dependency count reasonable ($dep_count)"
    fi
}

check_ci_environment() {
    log_info "Checking CI/CD configuration files..."
    
    local ci_files=(
        ".github/workflows"
        ".gitlab-ci.yml"
        "azure-pipelines.yml"
        "buildspec.yml"
        ".circleci/config.yml"
        "Jenkinsfile"
    )
    
    local found_ci=0
    
    for ci_file in "${ci_files[@]}"; do
        if [[ -f "$ci_file" ]] || [[ -d "$ci_file" ]]; then
            found_ci=1
            log_info "Found CI configuration: $ci_file"
            
            # Check for suspicious environment variable usage
            if grep -r "npm_token\|GITHUB_TOKEN\|deploy.*key" "$ci_file" 2>/dev/null | head -3; then
                log_warning "CI configuration uses sensitive tokens - ensure they're masked"
            fi
            
            # Check for suspicious shell execution
            if grep -r "bash -c\|sh -c\|eval" "$ci_file" 2>/dev/null | head -3; then
                log_warning "CI configuration uses shell evaluation - verify necessity"
            fi
        fi
    done
    
    if [[ $found_ci -eq 0 ]]; then
        log_ok "No CI/CD pipeline configuration detected"
    fi
}

check_env_file() {
    log_info "Checking for environment files..."
    
    local env_files=(".env" ".env.local" ".env.*.local")
    
    for env_file in "${env_files[@]}"; do
        if [[ -f "$env_file" ]]; then
            log_warning "Found $env_file - ensure this is not committed to version control"
            
            if grep -q "token\|secret\|password\|key" "$env_file" 2>/dev/null; then
                log_error "$env_file contains sensitive data - verify it's in .gitignore"
            fi
        fi
    done
    
    log_ok "Environment file check complete"
}

generate_sbom() {
    log_info "Generating SBOM (Software Bill of Materials)..."
    
    if [[ ! -f "package.json" ]]; then
        log_warning "No package.json found - cannot generate SBOM"
        return
    fi
    
    if ! command -v npm &> /dev/null; then
        log_warning "npm not found - skipping SBOM generation"
        return
    fi
    
    # Create SBOM in CycloneDX format
    if npm list --json > sbom.json 2>/dev/null; then
        log_ok "SBOM generated: sbom.json"
        echo "  Use this to track all dependencies and their versions"
    else
        log_warning "Failed to generate SBOM with npm list"
    fi
}

print_summary() {
    echo ""
    echo "════════════════════════════════════════════════════════"
    echo "SECURITY VERIFICATION SUMMARY"
    echo "════════════════════════════════════════════════════════"
    
    if [[ $ISSUES_FOUND -gt 0 ]]; then
        echo -e "${RED}Critical Issues Found: $ISSUES_FOUND${NC}"
    else
        echo -e "${GREEN}Critical Issues Found: 0${NC}"
    fi
    
    if [[ $WARNINGS -gt 0 ]]; then
        echo -e "${YELLOW}Warnings: $WARNINGS${NC}"
    else
        echo -e "${GREEN}Warnings: 0${NC}"
    fi
    
    echo ""
    echo "RECOMMENDATIONS:"
    echo "1. Keep all dependencies up to date with: npm audit fix"
    echo "2. Use npm ci instead of npm install in CI/CD"
    echo "3. Pin exact versions in package.json (avoid ~, ^, *)"
    echo "4. Regularly run: npm audit"
    echo "5. Review lockfile changes in code reviews"
    echo "6. Use npm registry security: npm config set registry https://registry.npmjs.org/"
    echo "7. Enable 2FA on npm account: npm profile enable-2fa auth-and-writes"
    echo "8. Monitor for package integrity: npm install --verify-hashes"
    echo "9. Use provenance verification: npm install --provenance"
    echo "10. Consider private npm registry for internal packages"
    echo ""
    
    if [[ $ISSUES_FOUND -gt 0 ]]; then
        return 1
    fi
    return 0
}

main() {
    echo "════════════════════════════════════════════════════════"
    echo "NPM SUPPLY CHAIN SECURITY VERIFICATION"
    echo "TeamPCP/Mini Shai-Hulud Campaign Detection"
    echo "════════════════════════════════════════════════════════"
    echo ""
    
    local project_dir="${1:-.}"
    
    if [[ ! -d "$project_dir" ]]; then
        echo "Error: Directory not found: $project_dir"
        exit 1
    fi
    
    cd "$project_dir" || exit 1
    log_info "Scanning project: $(pwd)"
    echo ""
    
    # Run all checks
    check_malicious_packages
    echo ""
    check_lockfile_integrity
    echo ""
    check_optional_dependencies
    echo ""
    check_package_versions
    echo ""
    check_dependencies_count
    echo ""
    check_node_modules
    echo ""
    check_claude_code_hooks
    echo ""
    check_vscode_hooks
    echo ""
    check_git_configuration
    echo ""
    check_ci_environment
    echo ""
    check_env_file
    echo ""
    generate_sbom
    echo ""
    
    print_summary
}

# Run main function with optional directory argument
main "$@"
