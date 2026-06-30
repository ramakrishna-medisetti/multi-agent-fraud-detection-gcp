#!/bin/bash

set -euo pipefail

echo "========================================"
echo "Week 25 Portfolio Package Validation"
echo "========================================"

echo
echo "1. Core folder validation"

for path in agents api rag mlops actions case_management agent_evaluation executive_dashboard monitoring bigquery docs; do
  if [[ ! -d "${path}" ]]; then
    echo "ERROR: Missing folder ${path}"
    exit 1
  fi
  echo "Folder found: ${path}"
done

echo
echo "2. Week documentation validation"

for week in 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24; do
  count=$(find docs -maxdepth 1 -type f -iname "week${week}-*.md" | wc -l | tr -d " ")
  if [[ "${count}" -lt 1 ]]; then
    echo "ERROR: Missing documentation for week ${week}"
    exit 1
  fi
  echo "Week ${week} documentation found."
done

echo
echo "3. Portfolio document validation"

for file in PORTFOLIO_README.md docs/platform-executive-summary.md docs/github-portfolio-story.md docs/architecture-review-guide.md; do
  if [[ ! -f "${file}" ]]; then
    echo "ERROR: Missing portfolio document ${file}"
    exit 1
  fi
  echo "Portfolio document found: ${file}"
done

echo
echo "4. Executive dashboard validation"
./executive_dashboard/validate_executive_dashboard.sh

echo
echo "5. Git status validation"
git status --short

echo
echo "========================================"
echo "Week 25 portfolio package validation completed successfully."
echo "========================================"
