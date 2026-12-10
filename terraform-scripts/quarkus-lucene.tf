# Create repository
resource "github_repository" "quarkus_lucene" {
  name                   = "quarkus-lucene"
  description            = "Quarkus Lucene Extension"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-lucene/dev"
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["quarkus-extension"]

  # Do not use the template below in new repositories. This is kept for backward compatibility with existing repositories
  template {
    owner      = "quarkiverse"
    repository = "quarkiverse-template"
  }
}

resource "github_repository_vulnerability_alerts" "quarkus_lucene" {
  repository = github_repository.quarkus_lucene.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_lucene" {
  name           = "quarkiverse-lucene"
  description    = "Quarkiverse team for the lucene extension"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_lucene" {
  team_id    = github_team.quarkus_lucene.id
  repository = github_repository.quarkus_lucene.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_lucene" {
  for_each = { for tm in ["dainiusjocas", "melloware"] : tm => tm }
  team_id  = github_team.quarkus_lucene.id
  username = each.value
  role     = "maintainer"
}

# Enable apps in repository
resource "github_app_installation_repository" "quarkus_lucene" {
  for_each = { for app in [local.applications.sync2jira_redhat] : app => app }
  # The installation id of the app (in the organization).
  installation_id = each.value
  repository      = github_repository.quarkus_lucene.name
}
