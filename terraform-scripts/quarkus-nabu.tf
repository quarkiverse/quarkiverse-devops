# Create repository
resource "github_repository" "quarkus_nabu" {
  name                   = "quarkus-nabu"
  description            = "Quarkus Nabu embeds a Peergos Nabu node in a Quarkus application: Inject CDI services to store and retrieve blocks by CID, manage peers, and work with DAGs and IPNS"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-nabu/dev"
  allow_update_branch    = true
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["quarkus-extension"]
}

# Enable vulnerability alerts
resource "github_repository_vulnerability_alerts" "quarkus_nabu" {
  repository = github_repository.quarkus_nabu.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_nabu" {
  name           = "quarkiverse-nabu"
  description    = "nabu team"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_nabu" {
  team_id    = github_team.quarkus_nabu.id
  repository = github_repository.quarkus_nabu.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_nabu" {
  for_each = { for tm in ["pedropietro"] : tm => tm }
  team_id  = github_team.quarkus_nabu.id
  username = each.value
  role     = "maintainer"
}

# Protect main branch using a ruleset
resource "github_repository_ruleset" "quarkus_nabu" {
  name        = "main"
  repository  = github_repository.quarkus_nabu.name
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
