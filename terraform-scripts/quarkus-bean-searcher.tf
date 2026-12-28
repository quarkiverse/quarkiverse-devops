# Create repository
resource "github_repository" "quarkus_bean_searcher" {
  name                   = "quarkus-bean-searcher"
  description            = "Read-only ORM focused on advanced queries"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-bean-searcher/dev"
  allow_update_branch    = true
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["quarkus-extension", "bean-searcher", "readonly-orm"]
}

# Enable vulnerability alerts
resource "github_repository_vulnerability_alerts" "quarkus_bean_searcher" {
  repository = github_repository.quarkus_bean_searcher.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_bean_searcher" {
  name           = "quarkiverse-bean-searcher"
  description    = "bean-searcher team"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_bean_searcher" {
  team_id    = github_team.quarkus_bean_searcher.id
  repository = github_repository.quarkus_bean_searcher.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_bean_searcher" {
  for_each = { for tm in ["troyzhxu"] : tm => tm }
  team_id  = github_team.quarkus_bean_searcher.id
  username = each.value
  role     = "maintainer"
}

# Protect main branch using a ruleset
resource "github_repository_ruleset" "quarkus_bean_searcher" {
  name        = "main"
  repository  = github_repository.quarkus_bean_searcher.name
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
