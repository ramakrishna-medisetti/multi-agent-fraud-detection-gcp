resource "google_pubsub_topic" "transactions_topic" {
  name = "transactions-topic"
}

resource "google_pubsub_subscription" "transactions_subscription" {
  name                 = "transactions-subscription"
  topic                = google_pubsub_topic.transactions_topic.name
  ack_deadline_seconds = 30
}

resource "google_pubsub_topic" "transactions_dlq_topic" {
  name = "transactions-dlq-topic"
}

resource "google_pubsub_topic" "fraud_score_topic" {
  name = "fraud-score-topic"
}

resource "google_pubsub_topic" "agent_events_topic" {
  name = "agent-events-topic"
}
