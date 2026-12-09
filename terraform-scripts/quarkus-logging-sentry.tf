# Create repository
resource "github_repository" "quarkus_logging_sentry" {
  name                   = "quarkus-logging-sentry"
  description            = "Quarkus extension for Sentry, a self-hosted or cloud-based error monitoring solution"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-logging-sentry/dev"
  allow_update_branch    = true
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["quarkus-extension"]
}

resource "github_repository_vulnerability_alerts" "quarkus_logging_sentry" {
  repository = github_repository.quarkus_logging_sentry.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_logging_sentry" {
  name           = "quarkiverse-logging-sentry"
  description    = "Quarkiverse team for the Sentry Logging extension"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_logging_sentry" {
  team_id    = github_team.quarkus_logging_sentry.id
  repository = github_repository.quarkus_logging_sentry.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_logging_sentry" {
  for_each = { for tm in ["gsmet", "ia3andy", "melloware"] : tm => tm }
  team_id  = github_team.quarkus_logging_sentry.id
  username = each.value
  role     = "maintainer"
}
