.PHONY: help install test scan clean docs

# Default target
.DEFAULT_GOAL := help

# Configuration
TOOLKIT_DIR := $(shell pwd)
SCRIPTS_DIR := $(TOOLKIT_DIR)/scripts
DOCS_DIR := $(TOOLKIT_DIR)/docs

# Colors
RED := \033[0;31m
GREEN := \033[0;32m
YELLOW := \033[1;33m
NC := \033[0m

help: ## Show this help message
	@echo "Supply Chain Security Toolkit - Available Commands"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(GREEN)%-15s$(NC) %s\n", $$1, $$2}'
	@echo ""

install: ## Install toolkit
	@echo "$(GREEN)Installing Supply Chain Security Toolkit$(NC)"
	chmod +x $(SCRIPTS_DIR)/*.sh $(SCRIPTS_DIR)/*.py
	@echo "$(GREEN)✓ Installation complete$(NC)"
	@echo ""
	@echo "Next steps:"
	@echo "  1. Add scripts to PATH: export PATH=\"$(SCRIPTS_DIR):$$PATH\""
	@echo "  2. Run a test scan: make test-scan"
	@echo "  3. Read documentation: make docs"

test-scan: ## Run security scan on current directory
	@echo "$(GREEN)Running security scan on $(PWD)$(NC)"
	@$(SCRIPTS_DIR)/supply-chain-checker.sh .
	@echo ""
	@echo "$(GREEN)Running advanced analysis...$(NC)"
	@python3 $(SCRIPTS_DIR)/supply-chain-analyzer.py .

test-npm: ## Test npm audit
	@echo "$(GREEN)Running npm audit$(NC)"
	@npm audit --audit-level=moderate || true

test-all: test-scan test-npm ## Run all tests

batch-scan: ## Scan multiple projects (edit examples/batch-scan.sh first)
	@chmod +x examples/batch-scan.sh
	@examples/batch-scan.sh

monitor-setup: ## Setup daily monitoring
	@echo "$(YELLOW)Setting up daily monitoring$(NC)"
	@chmod +x examples/daily-monitor.sh
	@echo ""
	@echo "To add to crontab, run:"
	@echo "  crontab -e"
	@echo ""
	@echo "Add this line (runs at 2 AM daily):"
	@echo "  0 2 * * * $(PWD)/examples/daily-monitor.sh"
	@echo ""
	@echo "Or setup as systemd timer (see docs/)"

docs: ## Show documentation
	@echo "$(GREEN)Supply Chain Security Documentation$(NC)"
	@echo ""
	@echo "Main documentation:"
	@echo "  README.md          - Project overview"
	@echo "  docs/GUIDE.md      - Comprehensive guide"
	@echo "  docs/QUICK_REFERENCE.txt - Quick lookup"
	@echo ""
	@echo "Open with: less docs/GUIDE.md"

quick-ref: ## Show quick reference
	@less $(DOCS_DIR)/QUICK_REFERENCE.txt

clean: ## Clean scan logs and artifacts
	@echo "$(YELLOW)Cleaning artifacts$(NC)"
	@rm -f _security*.log security_scan_*.log *_scan.log
	@rm -f audit.json sbom.json
	@rm -rf scan_results/
	@find . -name "__pycache__" -type d -exec rm -rf {} + 2>/dev/null || true
	@echo "$(GREEN)✓ Cleanup complete$(NC)"

lint: ## Lint scripts (requires shellcheck, pylint)
	@echo "$(GREEN)Linting bash scripts$(NC)"
	@shellcheck $(SCRIPTS_DIR)/*.sh || true
	@echo ""
	@echo "$(GREEN)Linting Python scripts$(NC)"
	@python3 -m pylint $(SCRIPTS_DIR)/*.py || true

format: ## Format scripts
	@echo "$(YELLOW)Formatting not implemented yet$(NC)"

setup-github: ## Setup GitHub Actions workflows
	@echo "$(GREEN)GitHub Actions workflows are ready$(NC)"
	@echo "Workflows location: .github/workflows/"
	@echo ""
	@echo "To enable:"
	@echo "  1. Push code to GitHub"
	@echo "  2. Workflows will activate automatically"
	@echo "  3. Check Actions tab for results"

setup-gitlab: ## Setup GitLab CI configuration
	@echo "$(GREEN)Creating GitLab CI configuration$(NC)"
	@{ \
		echo 'supply-chain-security:'; \
		echo '  stage: test'; \
		echo '  script:'; \
		echo '    - chmod +x ./scripts/supply-chain-checker.sh'; \
		echo '    - ./scripts/supply-chain-checker.sh .'; \
		echo '    - npm audit --audit-level=moderate'; \
		echo '  allow_failure: false'; \
	} > .gitlab-ci.yml
	@echo "$(GREEN)✓ .gitlab-ci.yml created$(NC)"
	@echo ""
	@echo "GitLab will run security checks on:"
	@echo "  - Push to any branch"
	@echo "  - Pull requests"
	@echo "  - Check CI/CD tab for results"

version: ## Show version info
	@echo "Supply Chain Security Toolkit"
	@echo "Version: 1.0.0"
	@echo "Status: Active (Threat: TeamPCP/Mini Shai-Hulud)"
	@echo ""
	@echo "Last Updated: June 1, 2026"
	@echo "Maintained by: Security Team"

report-issue: ## Instructions for reporting issues
	@echo "$(YELLOW)How to Report Issues$(NC)"
	@echo ""
	@echo "Security Issues:"
	@echo "  Use GitHub Security Advisory (DO NOT create public issues)"
	@echo "  https://github.com/pblanton/TeamPCP-ShaiHuludMini-Checker/security/advisories"
	@echo ""
	@echo "Bug Reports:"
	@echo "  Create GitHub Issue with:"
	@echo "  - Operating system and version"
	@echo "  - Bash/Python version"
	@echo "  - Steps to reproduce"
	@echo "  - Error messages and logs"
	@echo ""
	@echo "Feature Requests:"
	@echo "  Create GitHub Discussion or Issue with [FEATURE] prefix"

# Development targets
dev-setup: ## Setup development environment
	@echo "$(GREEN)Setting up development environment$(NC)"
	@chmod +x $(SCRIPTS_DIR)/*.sh $(SCRIPTS_DIR)/*.py examples/*.sh
	@python3 -m venv venv || true
	@echo "$(GREEN)✓ Dev setup complete$(NC)"

dev-test: ## Run all development tests
	@echo "$(GREEN)Running development tests$(NC)"
	@$(MAKE) test-all
	@$(MAKE) lint

# Info targets
show-config: ## Show current configuration
	@echo "$(GREEN)Configuration$(NC)"
	@echo ""
	@echo "Toolkit Directory: $(TOOLKIT_DIR)"
	@echo "Scripts Directory: $(SCRIPTS_DIR)"
	@echo "Documentation: $(DOCS_DIR)"
	@echo ""
	@echo "Environment Variables:"
	@echo "  SLACK_WEBHOOK: $(if $(SLACK_WEBHOOK),set,not set)"
	@echo "  EMAIL_ALERT: $(if $(EMAIL_ALERT),set,not set)"

list-scripts: ## List available scripts
	@echo "$(GREEN)Available Scripts$(NC)"
	@echo ""
	@ls -lh $(SCRIPTS_DIR)
	@echo ""
	@echo "Use: $(SCRIPTS_DIR)/script-name [options]"

requirements: ## Show system requirements
	@echo "$(GREEN)System Requirements$(NC)"
	@echo ""
	@echo "Bash Script:"
	@echo "  - Bash 4.0+"
	@echo "  - Standard Unix utilities: grep, sed, find, etc."
	@echo ""
	@echo "Python Script:"
	@echo "  - Python 3.7+"
	@echo "  - No external dependencies"
	@echo ""
	@echo "Optional:"
	@echo "  - npm (for npm audit integration)"
	@echo "  - git (for git analysis)"
	@echo "  - curl (for Slack notifications)"
	@echo ""
	@echo "Supported Platforms:"
	@echo "  - Linux (all distributions)"
	@echo "  - macOS"
	@echo "  - WSL (Windows Subsystem for Linux)"

.PHONY: help install test scan clean docs quick-ref lint format \
        setup-github setup-gitlab version report-issue dev-setup \
        dev-test show-config list-scripts requirements batch-scan \
        monitor-setup test-scan test-npm test-all
