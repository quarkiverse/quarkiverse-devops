# Create repository
resource "github_repository" "quarkus_test_html" {
  name                   = "quarkus-test-html"
  description            = "Utilities for testing server-side rendered pages, without a browser"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-test-html/dev"
  allow_update_branch    = true
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["quarkus-extension", "testing"]
}

# Enable vulnerability alerts
resource "github_repository_vulnerability_alerts" "quarkus_test_html" {
  repository = github_repository.quarkus_test_html.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_test_html" {
  name           = "quarkiverse-test-html"
  description    = "test-html team"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_test_html" {
  team_id    = github_team.quarkus_test_html.id
  repository = github_repository.quarkus_test_html.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_test_html" {
  for_each = { for tm in ["holly-cummins"] : tm => tm }
  team_id  = github_team.quarkus_test_html.id
  username = each.value
  role     = "maintainer"
}

# Protect main branch using a ruleset
resource "github_repository_ruleset" "quarkus_test_html" {
  name        = "main"
  repository  = github_repository.quarkus_test_html.name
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
