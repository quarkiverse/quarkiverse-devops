# Create repository
resource "github_repository" "quarkus_resend" {
  name                   = "quarkus-resend"
  description            = "Send emails with the Resend API from Quarkus, with Mailpit-backed Dev Services, Dev UI and native support"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-resend/dev"
  allow_update_branch    = true
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["quarkus-extension", "resend", "email", "mailpit", "dev-services"]
}

# Enable vulnerability alerts
resource "github_repository_vulnerability_alerts" "quarkus_resend" {
  repository = github_repository.quarkus_resend.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_resend" {
  name           = "quarkiverse-resend"
  description    = "resend team"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_resend" {
  team_id    = github_team.quarkus_resend.id
  repository = github_repository.quarkus_resend.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_resend" {
  for_each = { for tm in ["mathecruz", "omatheusmesmo"] : tm => tm }
  team_id  = github_team.quarkus_resend.id
  username = each.value
  role     = "maintainer"
}

# Protect main branch using a ruleset
resource "github_repository_ruleset" "quarkus_resend" {
  name        = "main"
  repository  = github_repository.quarkus_resend.name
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
