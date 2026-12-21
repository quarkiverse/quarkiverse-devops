# Create repository
resource "github_repository" "quarkus_authzen_enforcer" {
  name                   = "quarkus-authzen-enforcer"
  description            = "AuthZEN Policy Enforcement Point for Quarkus, backed by the authzen-enforcer client library"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-authzen-enforcer/dev"
  allow_update_branch    = true
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["quarkus-extension", "authzen", "authorization", "security", "pep", "pdp", "openid"]
}

# Enable vulnerability alerts
resource "github_repository_vulnerability_alerts" "quarkus_authzen_enforcer" {
  repository = github_repository.quarkus_authzen_enforcer.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_authzen_enforcer" {
  name           = "quarkiverse-authzen-enforcer"
  description    = "authzen-enforcer team"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_authzen_enforcer" {
  team_id    = github_team.quarkus_authzen_enforcer.id
  repository = github_repository.quarkus_authzen_enforcer.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_authzen_enforcer" {
  for_each = { for tm in ["hakdogan"] : tm => tm }
  team_id  = github_team.quarkus_authzen_enforcer.id
  username = each.value
  role     = "maintainer"
}

# Protect main branch using a ruleset
resource "github_repository_ruleset" "quarkus_authzen_enforcer" {
  name        = "main"
  repository  = github_repository.quarkus_authzen_enforcer.name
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
