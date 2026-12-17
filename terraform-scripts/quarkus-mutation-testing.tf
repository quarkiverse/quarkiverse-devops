# Create repository
resource "github_repository" "quarkus_mutation_testing" {
  name                   = "quarkus-mutation-testing"
  description            = "Mutation testing for annotations that Quarkus resolves at build time"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-mutation-testing/dev"
  allow_update_branch    = true
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["quarkus-extension", "mutation-testing", "testing"]
}

# Enable vulnerability alerts
resource "github_repository_vulnerability_alerts" "quarkus_mutation_testing" {
  repository = github_repository.quarkus_mutation_testing.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_mutation_testing" {
  name           = "quarkiverse-mutation-testing"
  description    = "mutation-testing team"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_mutation_testing" {
  team_id    = github_team.quarkus_mutation_testing.id
  repository = github_repository.quarkus_mutation_testing.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_mutation_testing" {
  for_each = { for tm in ["omatheusmesmo"] : tm => tm }
  team_id  = github_team.quarkus_mutation_testing.id
  username = each.value
  role     = "maintainer"
}

# Protect main branch using a ruleset
resource "github_repository_ruleset" "quarkus_mutation_testing" {
  name        = "main"
  repository  = github_repository.quarkus_mutation_testing.name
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
