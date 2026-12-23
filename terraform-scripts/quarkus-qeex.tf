# Create repository
resource "github_repository" "quarkus_qeex" {
  name                   = "quarkus-qeex"
  description            = "Generate typed REST error catalogs with stable IDs, HTTP statuses, and localized messages"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-qeex/dev"
  allow_update_branch    = true
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["quarkus-extension", "quarkus", "rest-api", "error-handling", "error-catalog", "localization", "code-generation"]
}

# Enable vulnerability alerts
resource "github_repository_vulnerability_alerts" "quarkus_qeex" {
  repository = github_repository.quarkus_qeex.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_qeex" {
  name           = "quarkiverse-qeex"
  description    = "qeex team"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_qeex" {
  team_id    = github_team.quarkus_qeex.id
  repository = github_repository.quarkus_qeex.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_qeex" {
  for_each = { for tm in ["fiorenzino"] : tm => tm }
  team_id  = github_team.quarkus_qeex.id
  username = each.value
  role     = "maintainer"
}

# Protect main branch using a ruleset
resource "github_repository_ruleset" "quarkus_qeex" {
  name        = "main"
  repository  = github_repository.quarkus_qeex.name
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
