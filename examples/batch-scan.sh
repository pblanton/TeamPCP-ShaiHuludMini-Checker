#!/bin/bash
#
# Example: Batch Scanning Multiple Projects
# Usage: ./examples/batch-scan.sh
#

set -e

# Configuration
SCRIPTS_DIR="./scripts"
LOG_DIR="./scan_results"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
REPORT="${LOG_DIR}/batch_report_${TIMESTAMP}.txt"

# Projects to scan
PROJECTS=(
    "$HOME/projects/project-a"
    "$HOME/projects/project-b"
    "$HOME/projects/project-c"
    "$HOME/projects/project-d"
)

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Initialize
mkdir -p "$LOG_DIR"
echo "Supply Chain Security - Batch Scan Report" > "$REPORT"
echo "Generated: $(date)" >> "$REPORT"
echo "" >> "$REPORT"

TOTAL_PROJECTS=0
PASSED_PROJECTS=0
FAILED_PROJECTS=0
ISSUES_FOUND=0

# Scan function
scan_project() {
    local project="$1"
    local project_name=$(basename "$project")
    
    if [[ ! -d "$project" ]]; then
        echo -e "${YELLOW}[SKIP]${NC} Not a directory: $project"
        return 0
    fi
    
    if [[ ! -f "$project/package.json" ]]; then
        echo -e "${YELLOW}[SKIP]${NC} No package.json in: $project"
        return 0
    fi
    
    ((TOTAL_PROJECTS++))
    
    echo -e "\n${GREEN}[${TOTAL_PROJECTS}]${NC} Scanning: $project_name"
    echo "Project: $project_name" >> "$REPORT"
    echo "Date: $(date)" >> "$REPORT"
    echo "---" >> "$REPORT"
    
    # Run bash checker
    if "$SCRIPTS_DIR/supply-chain-checker.sh" "$project" >> "$REPORT" 2>&1; then
        echo -e "  ${GREEN}✓${NC} Bash check passed"
        ((PASSED_PROJECTS++))
    else
        echo -e "  ${RED}✗${NC} Bash check found issues"
        ((FAILED_PROJECTS++))
        ((ISSUES_FOUND++))
    fi
    
    # Run Python analyzer
    if python3 "$SCRIPTS_DIR/supply-chain-analyzer.py" "$project" >> "$REPORT" 2>&1; then
        echo -e "  ${GREEN}✓${NC} Python analysis passed"
    else
        echo -e "  ${YELLOW}⚠${NC} Python analysis found issues"
        ((ISSUES_FOUND++))
    fi
    
    echo "" >> "$REPORT"
}

# Main
echo "Starting batch security scan..."
echo "Projects: ${#PROJECTS[@]}"
echo "Log directory: $LOG_DIR"
echo ""

for project in "${PROJECTS[@]}"; do
    scan_project "$project"
done

# Summary
echo ""
echo "════════════════════════════════════════════════════════"
echo "BATCH SCAN SUMMARY"
echo "════════════════════════════════════════════════════════"
echo "Total projects scanned: $TOTAL_PROJECTS"
echo -e "${GREEN}Passed: $PASSED_PROJECTS${NC}"
echo -e "${RED}Failed: $FAILED_PROJECTS${NC}"
echo "Total issues found: $ISSUES_FOUND"
echo ""
echo "Full report: $REPORT"
echo ""

# Add summary to report
echo "═══════════════════════════════════════════════════════" >> "$REPORT"
echo "SUMMARY" >> "$REPORT"
echo "═══════════════════════════════════════════════════════" >> "$REPORT"
echo "Total Projects: $TOTAL_PROJECTS" >> "$REPORT"
echo "Passed: $PASSED_PROJECTS" >> "$REPORT"
echo "Failed: $FAILED_PROJECTS" >> "$REPORT"
echo "Issues Found: $ISSUES_FOUND" >> "$REPORT"

if [[ $ISSUES_FOUND -gt 0 ]]; then
    echo -e "${RED}⚠ Security issues detected - review report${NC}"
    exit 1
else
    echo -e "${GREEN}✓ All projects passed security verification${NC}"
    exit 0
fi
