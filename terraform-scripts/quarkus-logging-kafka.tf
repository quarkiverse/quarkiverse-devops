# Create repository
resource "github_repository" "quarkus_logging_kafka" {
  name                   = "quarkus-logging-kafka"
  description            = "Quarkus logging extension sending log statements to Kafka."
  homepage_url           = "https://docs.quarkiverse.io/quarkus-logging-kafka/dev"
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["kafka", "logging", "quarkus", "quarkus-extension", "observability", "otel"]
}

resource "github_repository_vulnerability_alerts" "quarkus_logging_kafka" {
  repository = github_repository.quarkus_logging_kafka.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_logging_kafka" {
  name           = "quarkiverse-logging-kafka"
  description    = "Quarkiverse team for the logging-kafka extension"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_logging_kafka" {
  team_id    = github_team.quarkus_logging_kafka.id
  repository = github_repository.quarkus_logging_kafka.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_logging_kafka" {
  for_each = { for tm in ["cescoffier", "ozangunalp", "alesj"] : tm => tm }
  team_id  = github_team.quarkus_logging_kafka.id
  username = each.value
  role     = "maintainer"
}
