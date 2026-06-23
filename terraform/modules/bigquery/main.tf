resource "google_bigquery_dataset" "fraud_raw" {
  dataset_id                 = "fraud_raw"
  location                   = var.region
  delete_contents_on_destroy = true
}

resource "google_bigquery_dataset" "fraud_curated" {
  dataset_id                 = "fraud_curated"
  location                   = var.region
  delete_contents_on_destroy = true
}

resource "google_bigquery_dataset" "fraud_ml" {
  dataset_id                 = "fraud_ml"
  location                   = var.region
  delete_contents_on_destroy = true
}

resource "google_bigquery_dataset" "fraud_semantic" {
  dataset_id                 = "fraud_semantic"
  location                   = var.region
  delete_contents_on_destroy = true
}

resource "google_bigquery_dataset" "fraud_audit" {
  dataset_id                 = "fraud_audit"
  location                   = var.region
  delete_contents_on_destroy = true
}
