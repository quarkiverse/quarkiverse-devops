# Create repository
resource "github_repository" "quarkus_github_api" {
  name                   = "quarkus-github-api"
  description            = "Quarkus extension for the Hub4j GitHub API"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-github-api/dev"
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  has_projects           = true
  topics                 = ["quarkus-extension"]

  # Do not use the template below in new repositories. This is kept for backward compatibility with existing repositories
  template {
    owner      = "quarkiverse"
    repository = "quarkiverse-template"
  }
}

resource "github_repository_vulnerability_alerts" "quarkus_github_api" {
  repository = github_repository.quarkus_github_api.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_github_api" {
  name           = "quarkiverse-github-api"
  description    = "Quarkiverse team for the GitHub API extension"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_github_api" {
  team_id    = github_team.quarkus_github_api.id
  repository = github_repository.quarkus_github_api.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_github_api" {
  for_each = { for tm in ["gsmet"] : tm => tm }
  team_id  = github_team.quarkus_github_api.id
  username = each.value
  role     = "maintainer"
}
