# Contributing to Supply Chain Security Toolkit

Thank you for your interest in contributing! This document provides guidelines and instructions.

## How to Contribute

### Reporting Issues

Found a bug or security issue?

1. **Check existing issues** - Avoid duplicates
2. **Use security advisory** for security findings - DO NOT create public issues for security vulnerabilities
3. **Provide details**:
   - Operating system and version
   - Bash/Python version
   - Example that triggers the issue
   - Expected vs actual behavior
   - Error messages and logs

### Adding New Threat Signatures

The threat landscape evolves constantly. Help us stay current:

1. **Find a new compromised package** from recent supply chain attacks
2. **Add to malicious packages list**:
   - Bash: `MALICIOUS_PACKAGES` array in `scripts/supply-chain-checker.sh`
   - Python: `self.compromised_packages` set in `scripts/supply-chain-analyzer.py`
3. **Include reference** - Link to advisory/blog post
4. **Test thoroughly** - Ensure no false positives

### Improving Detection

Better detection patterns help everyone:

1. **Identify new behavioral indicators** - eval patterns, exfiltration signatures, etc.
2. **Update regex patterns** - Improve accuracy while minimizing false positives
3. **Test extensively** - Verify against legitimate packages
4. **Document rationale** - Why this pattern matters

### Documentation Updates

Help improve clarity and completeness:

- Fix typos
- Clarify instructions
- Add examples
- Improve organization
- Translate to other languages (consider creating new branch)

## Development Workflow

### Setup Development Environment

```bash
# Clone fork
git clone https://github.com/pblanton/TeamPCP-ShaiHuludMini-Checker.git
cd supply-chain-security

# Create feature branch
git checkout -b feature/improved-detection

# Make changes...
```

### Testing Changes

```bash
# Test bash script
./scripts/supply-chain-checker.sh /path/to/test/project

# Test Python script
python3 scripts/supply-chain-analyzer.py /path/to/test/project

# Test on multiple projects
for project in ~/test-projects/*; do
  echo "Testing: $project"
  ./scripts/supply-chain-checker.sh "$project" || echo "Failed on $project"
done
```

### Code Style

#### Bash
```bash
# Use 4-space indentation
# Add comments for complex logic
# Use descriptive variable names
# Quote all variables: "$var" not $var
# Use [[ ]] instead of [ ]
```

#### Python
```python
# Follow PEP 8
# Use type hints where helpful
# Add docstrings to functions
# Use descriptive names
# Maximum line length: 100 characters
```

### Commit Messages

Follow conventional commits:

```
type(scope): brief description

Longer explanation if needed. Reference issues:
Fixes #123
Relates to #456

- Bullet point for changes
- Another change
```

**Types**: feat, fix, docs, refactor, test, perf

### Pull Request Process

1. **Update code** with your improvements
2. **Test thoroughly** - Run both scripts on test projects
3. **Update documentation** - Keep README and guides current
4. **Submit PR** with clear description
5. **Reference issues** - Link to related issues
6. **Respond to review** - Address feedback promptly

## Reporting Security Issues

⚠️ **DO NOT create public issues for security vulnerabilities**

Instead:

1. Go to [Security Advisories](../../security/advisories)
2. Click "Report a vulnerability"
3. Provide details (with proof of concept if applicable)
4. Allow time for response before disclosure

## Code Review

All submissions require code review. Reviewers will check:

- ✅ Correctness - Does it work as intended?
- ✅ Performance - No degradation?
- ✅ Security - No new vulnerabilities?
- ✅ Tests - Adequately tested?
- ✅ Documentation - Clear and complete?
- ✅ Style - Follows guidelines?

## Recognition

Contributors are recognized in:
- `CONTRIBUTORS.md` file
- GitHub contributors page
- Release notes for significant contributions

## Code of Conduct

### Our Pledge

We are committed to providing a welcoming and inspiring community for all.

### Our Standards

Examples of behavior that contributes to a positive environment:

- Using welcoming and inclusive language
- Being respectful of differing opinions and experiences
- Gracefully accepting constructive criticism
- Focusing on what is best for the community
- Showing empathy towards other community members

Examples of unacceptable behavior include:

- Harassment, intimidation, or discrimination
- Offensive comments related to personal characteristics
- Deliberate disruption of discussions
- Unwanted attention or advances
- Publishing others' private information

### Enforcement

Instances of abusive, harassing, or otherwise unacceptable behavior may be reported to the project maintainers. All complaints will be reviewed and investigated.

## Questions?

- 📖 Check the [documentation](docs/)
- 💬 Open a discussion
- 📧 Contact maintainers

## Resources

- [Conventional Commits](https://www.conventionalcommits.org/)
- [GitHub Flow Guide](https://guides.github.com/introduction/flow/)
- [How to Write Good Commit Messages](https://chris.beams.io/posts/git-commit/)

---

Thank you for making this security toolkit better! 🙏
