# Create repository
resource "github_repository" "quarkus_undertow_websockets" {
  name                   = "quarkus-undertow-websockets"
  description            = "Jakarta WebSocket support in Quarkus"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-undertow-websockets/dev"
  allow_update_branch    = true
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["quarkus-extension", "websockets"]
}

# Enable vulnerability alerts
resource "github_repository_vulnerability_alerts" "quarkus_undertow_websockets" {
  repository = github_repository.quarkus_undertow_websockets.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_undertow_websockets" {
  name           = "quarkiverse-undertow-websockets"
  description    = "undertow-websockets team"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_undertow_websockets" {
  team_id    = github_team.quarkus_undertow_websockets.id
  repository = github_repository.quarkus_undertow_websockets.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_undertow_websockets" {
  for_each = { for tm in ["mkouba", "gsmet"] : tm => tm }
  team_id  = github_team.quarkus_undertow_websockets.id
  username = each.value
  role     = "maintainer"
}

# Protect main branch using a ruleset
resource "github_repository_ruleset" "quarkus_undertow_websockets" {
  name        = "main"
  repository  = github_repository.quarkus_undertow_websockets.name
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["~DEFAULT_BRANCH"]
      exclude = []
    }
  }

  bypass_actors {
    actor_id    = data.github_app.quarkiverse_ci.id
    actor_type  = "Integration"
    bypass_mode = "always"
  }

  rules {
    # Prevent force push
    non_fast_forward = true
    # Require pull request reviews before merging
    pull_request {

    }
  }
}
