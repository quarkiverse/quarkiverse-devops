# Create repository
resource "github_repository" "quarkus_oracle_cloud" {
  name                   = "quarkus-oracle-cloud"
  description            = "Use Oracle Cloud Infrastructure (OCI) services in Quarkus applications"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-oracle-cloud/dev"
  allow_update_branch    = true
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["quarkus-extension", "oracle-cloud", "oci", "object-storage", "cloud"]
}

# Enable vulnerability alerts
resource "github_repository_vulnerability_alerts" "quarkus_oracle_cloud" {
  repository = github_repository.quarkus_oracle_cloud.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_oracle_cloud" {
  name           = "quarkiverse-oracle-cloud"
  description    = "oracle-cloud team"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_oracle_cloud" {
  team_id    = github_team.quarkus_oracle_cloud.id
  repository = github_repository.quarkus_oracle_cloud.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_oracle_cloud" {
  for_each = { for tm in ["omatheusmesmo"] : tm => tm }
  team_id  = github_team.quarkus_oracle_cloud.id
  username = each.value
  role     = "maintainer"
}

# Protect main branch using a ruleset
resource "github_repository_ruleset" "quarkus_oracle_cloud" {
  name        = "main"
  repository  = github_repository.quarkus_oracle_cloud.name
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
