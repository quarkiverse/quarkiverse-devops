# Create repository
resource "github_repository" "quarkus_systemd_notify" {
  name                   = "quarkus-systemd-notify"
  description            = "This extension enables integrating systemd-notify with Quarkus"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-systemd-notify/dev"
  allow_update_branch    = true
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  has_projects           = true
  topics                 = ["quarkus-extension", "systemd-notify", "quarkus", "linux", "systemd"]
}

resource "github_repository_vulnerability_alerts" "quarkus_systemd_notify" {
  repository = github_repository.quarkus_systemd_notify.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_systemd_notify" {
  name           = "quarkiverse-systemd-notify"
  description    = "systemd-notify team"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_systemd_notify" {
  team_id    = github_team.quarkus_systemd_notify.id
  repository = github_repository.quarkus_systemd_notify.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_systemd_notify" {
  for_each = { for tm in ["Eng-Fouad"] : tm => tm }
  team_id  = github_team.quarkus_systemd_notify.id
  username = each.value
  role     = "maintainer"
}