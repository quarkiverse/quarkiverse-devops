# Create repository
resource "github_repository" "quarkus_jackson_jq" {
  name                   = "quarkus-jackson-jq"
  description            = "Quarkus extension for the Jackson JQ library"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-jackson-jq/dev"
  allow_update_branch    = true
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["quarkus-extension"]
}

resource "github_repository_vulnerability_alerts" "quarkus_jackson_jq" {
  repository = github_repository.quarkus_jackson_jq.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_jackson_jq" {
  name           = "quarkiverse-jackson-jq"
  description    = "Quarkiverse team for the Jackson JQ extension"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_jackson_jq" {
  team_id    = github_team.quarkus_jackson_jq.id
  repository = github_repository.quarkus_jackson_jq.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_jackson_jq" {
  for_each = { for tm in ["ricardozanini", "aloubyansky", "evacchi", "hbelmiro"] : tm => tm }
  team_id  = github_team.quarkus_jackson_jq.id
  username = each.value
  role     = "maintainer"
}

# Enable apps in repository
resource "github_app_installation_repository" "quarkus_jackson_jq" {
  for_each = { for app in [local.applications.renovate] : app => app }
  # The installation id of the app (in the organization).
  installation_id = each.value
  repository      = github_repository.quarkus_jackson_jq.name
}
