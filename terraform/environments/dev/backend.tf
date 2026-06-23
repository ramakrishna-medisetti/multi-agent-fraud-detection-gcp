terraform {
  backend "gcs" {
    bucket = "agentic-fraud-poc-1782221815-tf-state"
    prefix = "terraform/state/dev"
  }
}
