#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"
DASHBOARD_NAME="Agentic Fraud API Operations Dashboard"
DASHBOARD_JSON="monitoring/dashboards/fraud_api_dashboard.json"

cd "$(dirname "$0")/.."

echo "Using project: ${PROJECT_ID}"
gcloud config set project "${PROJECT_ID}"

echo "Generating dashboard JSON: ${DASHBOARD_JSON}"

cat > "${DASHBOARD_JSON}" <<EOF
{
  "displayName": "${DASHBOARD_NAME}",
  "gridLayout": {
    "columns": 2,
    "widgets": [
      {
        "title": "Fraud Decisions Completed per Minute",
        "xyChart": {
          "dataSets": [
            {
              "timeSeriesQuery": {
                "timeSeriesFilter": {
                  "filter": "metric.type=\"logging.googleapis.com/user/fraud_decision_completed_count\" AND resource.type=\"cloud_run_revision\"",
                  "aggregation": {
                    "alignmentPeriod": "60s",
                    "perSeriesAligner": "ALIGN_DELTA",
                    "crossSeriesReducer": "REDUCE_SUM"
                  }
                }
              },
              "plotType": "LINE"
            }
          ],
          "timeshiftDuration": "0s",
          "yAxis": {
            "label": "completed decisions/min",
            "scale": "LINEAR"
          }
        }
      },
      {
        "title": "API Requests Completed per Minute",
        "xyChart": {
          "dataSets": [
            {
              "timeSeriesQuery": {
                "timeSeriesFilter": {
                  "filter": "metric.type=\"logging.googleapis.com/user/fraud_api_request_completed_count\" AND resource.type=\"cloud_run_revision\"",
                  "aggregation": {
                    "alignmentPeriod": "60s",
                    "perSeriesAligner": "ALIGN_DELTA",
                    "crossSeriesReducer": "REDUCE_SUM"
                  }
                }
              },
              "plotType": "LINE"
            }
          ],
          "timeshiftDuration": "0s",
          "yAxis": {
            "label": "api requests/min",
            "scale": "LINEAR"
          }
        }
      },
      {
        "title": "Unauthorized / Forbidden Requests per Minute",
        "xyChart": {
          "dataSets": [
            {
              "timeSeriesQuery": {
                "timeSeriesFilter": {
                  "filter": "metric.type=\"logging.googleapis.com/user/fraud_api_unauthorized_count\" AND resource.type=\"cloud_run_revision\"",
                  "aggregation": {
                    "alignmentPeriod": "60s",
                    "perSeriesAligner": "ALIGN_DELTA",
                    "crossSeriesReducer": "REDUCE_SUM"
                  }
                }
              },
              "plotType": "LINE"
            }
          ],
          "timeshiftDuration": "0s",
          "yAxis": {
            "label": "4xx requests/min",
            "scale": "LINEAR"
          }
        }
      },
      {
        "title": "Server Errors per Minute",
        "xyChart": {
          "dataSets": [
            {
              "timeSeriesQuery": {
                "timeSeriesFilter": {
                  "filter": "metric.type=\"logging.googleapis.com/user/fraud_api_server_error_count\" AND resource.type=\"cloud_run_revision\"",
                  "aggregation": {
                    "alignmentPeriod": "60s",
                    "perSeriesAligner": "ALIGN_DELTA",
                    "crossSeriesReducer": "REDUCE_SUM"
                  }
                }
              },
              "plotType": "LINE"
            }
          ],
          "timeshiftDuration": "0s",
          "yAxis": {
            "label": "5xx requests/min",
            "scale": "LINEAR"
          }
        }
      },
      {
        "title": "Fraud Decision Failures per Minute",
        "xyChart": {
          "dataSets": [
            {
              "timeSeriesQuery": {
                "timeSeriesFilter": {
                  "filter": "metric.type=\"logging.googleapis.com/user/fraud_decision_failed_count\" AND resource.type=\"cloud_run_revision\"",
                  "aggregation": {
                    "alignmentPeriod": "60s",
                    "perSeriesAligner": "ALIGN_DELTA",
                    "crossSeriesReducer": "REDUCE_SUM"
                  }
                }
              },
              "plotType": "LINE"
            }
          ],
          "timeshiftDuration": "0s",
          "yAxis": {
            "label": "failed decisions/min",
            "scale": "LINEAR"
          }
        }
      }
    ]
  }
}
EOF

echo "Checking for existing dashboard..."
EXISTING_DASHBOARD=$(gcloud monitoring dashboards list \
  --project="${PROJECT_ID}" \
  --filter="displayName=\"${DASHBOARD_NAME}\"" \
  --format="value(name)" | head -n 1 || true)

if [[ -n "${EXISTING_DASHBOARD}" ]]; then
  echo "Existing dashboard found: ${EXISTING_DASHBOARD}"
  echo "Deleting existing dashboard to avoid duplicates..."
  gcloud monitoring dashboards delete "${EXISTING_DASHBOARD}" \
    --project="${PROJECT_ID}" \
    --quiet
fi

echo "Creating dashboard..."
gcloud monitoring dashboards create \
  --project="${PROJECT_ID}" \
  --config-from-file="${DASHBOARD_JSON}"

echo
echo "Dashboard created successfully."
gcloud monitoring dashboards list \
  --project="${PROJECT_ID}" \
  --filter="displayName=\"${DASHBOARD_NAME}\"" \
  --format="table(name,displayName)"