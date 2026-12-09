# Create repository
resource "github_repository" "quarkus_rsocket" {
  name                   = "quarkus-rsocket"
  description            = "Quarkus RSocket extension"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-rsocket/dev"
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["quarkus-extension"]
}

resource "github_repository_vulnerability_alerts" "quarkus_rsocket" {
  repository = github_repository.quarkus_rsocket.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_rsocket" {
  name           = "quarkiverse-rsocket"
  description    = "Quarkiverse team for the rsocket extension"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_rsocket" {
  team_id    = github_team.quarkus_rsocket.id
  repository = github_repository.quarkus_rsocket.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_rsocket" {
  for_each = { for tm in ["dufoli"] : tm => tm }
  team_id  = github_team.quarkus_rsocket.id
  username = each.value
  role     = "maintainer"
}
