# Create repository
resource "github_repository" "quarkus_jsch" {
  name                   = "quarkus-jsch"
  description            = "Quarkus JSch extension"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-jsch/dev"
  allow_update_branch    = true
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["quarkus-extension"]
}

resource "github_repository_vulnerability_alerts" "quarkus_jsch" {
  repository = github_repository.quarkus_jsch.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_jsch" {
  name           = "quarkiverse-jsch"
  description    = "Quarkiverse team for the JSch extension"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_jsch" {
  team_id    = github_team.quarkus_jsch.id
  repository = github_repository.quarkus_jsch.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_jsch" {
  for_each = { for tm in ["gastaldi"] : tm => tm }
  team_id  = github_team.quarkus_jsch.id
  username = each.value
  role     = "maintainer"
}

# Enable apps in repository
resource "github_app_installation_repository" "quarkus_jsch" {
  for_each = { for app in [local.applications.renovate] : app => app }
  # The installation id of the app (in the organization).
  installation_id = each.value
  repository      = github_repository.quarkus_jsch.name
}
