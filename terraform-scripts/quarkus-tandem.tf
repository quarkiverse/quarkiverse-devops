# Create repository
resource "github_repository" "quarkus_tandem" {
  name                   = "quarkus-tandem"
  description            = "Transactional outbox for Quarkus: reliable, ordered event delivery from your database to Kafka"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-tandem/dev"
  allow_update_branch    = true
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["quarkus-extension", "outbox", "transactional-outbox", "kafka", "event-driven", "postgresql"]
}

# Enable vulnerability alerts
resource "github_repository_vulnerability_alerts" "quarkus_tandem" {
  repository = github_repository.quarkus_tandem.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_tandem" {
  name           = "quarkiverse-tandem"
  description    = "tandem team"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_tandem" {
  team_id    = github_team.quarkus_tandem.id
  repository = github_repository.quarkus_tandem.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_tandem" {
  for_each = { for tm in ["alirux", "filippobuletto"] : tm => tm }
  team_id  = github_team.quarkus_tandem.id
  username = each.value
  role     = "maintainer"
}

# Protect main branch using a ruleset
resource "github_repository_ruleset" "quarkus_tandem" {
  name        = "main"
  repository  = github_repository.quarkus_tandem.name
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
