# Create repository
resource "github_repository" "quarkus_logging_cloudwatch" {
  name                   = "quarkus-logging-cloudwatch"
  description            = "Quarkus Amazon CloudWatch Logging extension"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-logging-cloudwatch/dev"
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["cloudwatch", "quarkus-extension", "logging"]
}

resource "github_repository_vulnerability_alerts" "quarkus_logging_cloudwatch" {
  repository = github_repository.quarkus_logging_cloudwatch.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_logging_cloudwatch" {
  name           = "quarkiverse-logging-cloudwatch"
  description    = "Quarkiverse team for the logging-cloudwatch extension"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_logging_cloudwatch" {
  team_id    = github_team.quarkus_logging_cloudwatch.id
  repository = github_repository.quarkus_logging_cloudwatch.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_logging_cloudwatch" {
  for_each = { for tm in ["pilhuhn", "bennetelli", "gwenneg"] : tm => tm }
  team_id  = github_team.quarkus_logging_cloudwatch.id
  username = each.value
  role     = "maintainer"
}
