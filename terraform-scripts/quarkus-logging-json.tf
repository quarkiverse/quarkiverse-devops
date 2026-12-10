# Create repository
resource "github_repository" "quarkus_logging_json" {
  name                   = "quarkus-logging-json"
  description            = "Quarkus logging extension outputting the logging in json."
  homepage_url           = "https://docs.quarkiverse.io/quarkus-logging-json/dev"
  allow_update_branch    = true
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["json", "logging", "hacktoberfest", "quarkus", "quarkus-extension"]
}

resource "github_repository_vulnerability_alerts" "quarkus_logging_json" {
  repository = github_repository.quarkus_logging_json.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_logging_json" {
  name           = "quarkiverse-logging-json"
  description    = "Quarkiverse team for the logging-json extension"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_logging_json" {
  team_id    = github_team.quarkus_logging_json.id
  repository = github_repository.quarkus_logging_json.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_logging_json" {
  for_each = { for tm in ["SlyngDK", "omatheusmesmo"] : tm => tm }
  team_id  = github_team.quarkus_logging_json.id
  username = each.value
  role     = "maintainer"
}

# Enable apps in repository
resource "github_app_installation_repository" "quarkus_logging_json" {
  for_each = { for app in [local.applications.renovate] : app => app }
  # The installation id of the app (in the organization).
  installation_id = each.value
  repository      = github_repository.quarkus_logging_json.name
}
