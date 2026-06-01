#!/bin/bash
#
# Example: Automated Daily Security Monitoring
# Usage: Add to crontab or systemd timer
# Crontab: 0 2 * * * /path/to/examples/daily-monitor.sh
#

set -e

# Configuration
TOOLKIT_DIR="/path/to/supply-chain-security"
MONITOR_PROJECTS=(
    "$HOME/projects/my-node-app"
    "$HOME/projects/critical-app"
)

LOG_DIR="${TOOLKIT_DIR}/logs"
SLACK_WEBHOOK="${SLACK_WEBHOOK:-}"  # Set via environment
EMAIL_ALERT="${EMAIL_ALERT:-}"       # Set via environment

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
LOG_FILE="${LOG_DIR}/daily_scan_${TIMESTAMP}.log"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Initialize
mkdir -p "$LOG_DIR"

# Logging function
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# Slack notification
notify_slack() {
    local message="$1"
    local severity="${2:-info}"
    
    if [[ -z "$SLACK_WEBHOOK" ]]; then
        return
    fi
    
    local color="36FFBD"  # green
    if [[ "$severity" == "error" ]]; then
        color="FF0000"  # red
    elif [[ "$severity" == "warning" ]]; then
        color="FFAA00"  # orange
    fi
    
    curl -X POST -H 'Content-type: application/json' \
        --data "{
            \"attachments\": [{
                \"color\": \"${color}\",
                \"title\": \"Supply Chain Security Alert\",
                \"text\": \"${message}\",
                \"ts\": $(date +%s)
            }]
        }" \
        "$SLACK_WEBHOOK" 2>/dev/null || true
}

# Email notification
notify_email() {
    local subject="$1"
    local message="$2"
    
    if [[ -z "$EMAIL_ALERT" ]]; then
        return
    fi
    
    echo "$message" | mail -s "$subject" "$EMAIL_ALERT" 2>/dev/null || true
}

# Main scan
log "Starting daily supply chain security scan"
log "Monitoring ${#MONITOR_PROJECTS[@]} projects"

ISSUES_FOUND=0
FAILED_PROJECTS=()

for project in "${MONITOR_PROJECTS[@]}"; do
    project_name=$(basename "$project")
    
    if [[ ! -d "$project" ]]; then
        log "${YELLOW}SKIP${NC}: Not a directory: $project"
        continue
    fi
    
    if [[ ! -f "$project/package.json" ]]; then
        log "${YELLOW}SKIP${NC}: No package.json in: $project"
        continue
    fi
    
    log "Scanning: $project_name"
    
    # Run security checks
    cd "$project"
    
    if ! "${TOOLKIT_DIR}/scripts/supply-chain-checker.sh" . >> "$LOG_FILE" 2>&1; then
        log "${RED}FAILED${NC}: Security check failed for $project_name"
        FAILED_PROJECTS+=("$project_name")
        ((ISSUES_FOUND++))
    fi
    
    if ! npm audit --audit-level=moderate >> "$LOG_FILE" 2>&1; then
        log "${YELLOW}WARNING${NC}: npm audit found issues in $project_name"
        ((ISSUES_FOUND++))
    fi
    
    cd - > /dev/null
done

# Report results
echo "" | tee -a "$LOG_FILE"
log "════════════════════════════════════════════════════════"
log "DAILY SCAN SUMMARY"
log "════════════════════════════════════════════════════════"
log "Projects scanned: ${#MONITOR_PROJECTS[@]}"
log "Issues found: $ISSUES_FOUND"
log "Failed projects: ${#FAILED_PROJECTS[@]}"

if [[ $ISSUES_FOUND -gt 0 ]]; then
    log "${RED}⚠ Security issues detected${NC}"
    
    # Alert via Slack
    SLACK_MSG="🚨 Supply Chain Security Alert\n"
    SLACK_MSG+="Issues found: $ISSUES_FOUND\n"
    SLACK_MSG+="Failed projects: ${FAILED_PROJECTS[*]}\n"
    SLACK_MSG+="Log: $LOG_FILE"
    notify_slack "$SLACK_MSG" "error"
    
    # Alert via email
    EMAIL_MSG="Supply Chain Security Alert\n\n"
    EMAIL_MSG+="Issues found: $ISSUES_FOUND\n"
    EMAIL_MSG+="Failed projects: ${FAILED_PROJECTS[*]}\n\n"
    EMAIL_MSG+="Log file: $LOG_FILE\n\n"
    EMAIL_MSG+="Please review and take action immediately."
    notify_email "🚨 Supply Chain Security Alert" "$EMAIL_MSG"
    
    exit 1
else
    log "${GREEN}✓ All security checks passed${NC}"
    
    # Notify success
    notify_slack "✅ Daily supply chain security scan completed successfully" "info"
    
    exit 0
fi
