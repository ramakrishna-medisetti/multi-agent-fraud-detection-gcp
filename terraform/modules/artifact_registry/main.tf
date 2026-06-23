resource "google_artifact_registry_repository" "platform_repo" {
  location      = var.region
  repository_id = "fraud-platform-repo"
  description   = "Docker repository for streaming applications and MCP gateways"
  format        = "DOCKER"
}
