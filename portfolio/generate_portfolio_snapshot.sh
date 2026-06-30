#!/bin/bash

set -euo pipefail

echo "========================================"
echo "Agentic Fraud Decision Platform Portfolio Snapshot"
echo "========================================"

echo
echo "1. Latest Git Commits"
git log --oneline -10

echo
echo "2. Repository Structure Snapshot"
find . -maxdepth 2 -type d | sort | sed "s#^\./##" | head -80

echo
echo "3. Executive Dashboard Summary"
./executive_dashboard/generate_executive_summary.sh

echo
echo "4. Portfolio Documents"
ls -1 PORTFOLIO_README.md docs/platform-executive-summary.md docs/github-portfolio-story.md docs/architecture-review-guide.md

echo
echo "========================================"
echo "Portfolio snapshot generated successfully."
echo "========================================"
