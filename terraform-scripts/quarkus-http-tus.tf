# Create repository
resource "github_repository" "quarkus_http_tus" {
  name                   = "quarkus-http-tus"
  description            = "Server and client for the TUS resumable upload protocol"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-http-tus/dev"
  allow_update_branch    = true
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["quarkus-extension", "tus", "resumable-upload", "file-upload"]
}

# Enable vulnerability alerts
resource "github_repository_vulnerability_alerts" "quarkus_http_tus" {
  repository = github_repository.quarkus_http_tus.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_http_tus" {
  name           = "quarkiverse-http-tus"
  description    = "http-tus team"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_http_tus" {
  team_id    = github_team.quarkus_http_tus.id
  repository = github_repository.quarkus_http_tus.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_http_tus" {
  for_each = { for tm in ["jnbdz"] : tm => tm }
  team_id  = github_team.quarkus_http_tus.id
  username = each.value
  role     = "maintainer"
}

# Protect main branch using a ruleset
resource "github_repository_ruleset" "quarkus_http_tus" {
  name        = "main"
  repository  = github_repository.quarkus_http_tus.name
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
