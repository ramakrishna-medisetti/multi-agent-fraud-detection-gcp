#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"
SECRET_NAME="fraud-api-key"

echo "========================================"
echo "Week 18 Disable Old API Key Versions"
echo "========================================"

echo
echo "1. Listing enabled secret versions"

gcloud secrets versions list "${SECRET_NAME}" \
  --project="${PROJECT_ID}" \
  --filter="state=ENABLED" \
  --sort-by="~createTime" \
  --format="table(name,state,createTime)"

LATEST_VERSION=$(gcloud secrets versions list "${SECRET_NAME}" \
  --project="${PROJECT_ID}" \
  --filter="state=ENABLED" \
  --sort-by="~createTime" \
  --format="value(name)" | head -n 1)

echo
echo "Latest enabled version to keep: ${LATEST_VERSION}"

OLD_VERSIONS=$(gcloud secrets versions list "${SECRET_NAME}" \
  --project="${PROJECT_ID}" \
  --filter="state=ENABLED" \
  --sort-by="~createTime" \
  --format="value(name)" | tail -n +2 || true)

if [[ -z "${OLD_VERSIONS}" ]]; then
  echo "No old enabled versions found. Nothing to disable."
else
  echo
  echo "2. Disabling old enabled versions"

  while read -r VERSION; do
    if [[ -n "${VERSION}" ]]; then
      echo "Disabling version: ${VERSION}"
      gcloud secrets versions disable "${VERSION}" \
        --secret="${SECRET_NAME}" \
        --project="${PROJECT_ID}" \
        --quiet
    fi
  done <<< "${OLD_VERSIONS}"
fi

echo
echo "3. Final secret version state"

gcloud secrets versions list "${SECRET_NAME}" \
  --project="${PROJECT_ID}" \
  --format="table(name,state,createTime)"

echo
echo "========================================"
echo "Old API key secret versions disabled successfully."
echo "========================================"