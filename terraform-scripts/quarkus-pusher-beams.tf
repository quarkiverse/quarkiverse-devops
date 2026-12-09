# Create repository
resource "github_repository" "quarkus_pusher_beams" {
  name                   = "quarkus-pusher-beams"
  description            = "Pusher beams is a notification solution (saas) to send notifications to Android, iOS, Web clients (single/grouped notification, topic based notification, authenticated clients notifications)"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-pusher-beams/dev"
  allow_update_branch    = true
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["quarkus-extension"]
}

resource "github_repository_vulnerability_alerts" "quarkus_pusher_beams" {
  repository = github_repository.quarkus_pusher_beams.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_pusher_beams" {
  name           = "quarkiverse-pusher-beams"
  description    = "Quarkus Pusher Beams team"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_pusher_beams" {
  team_id    = github_team.quarkus_pusher_beams.id
  repository = github_repository.quarkus_pusher_beams.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_pusher_beams" {
  for_each = { for tm in ["nicolas-vivot"] : tm => tm }
  team_id  = github_team.quarkus_pusher_beams.id
  username = each.value
  role     = "maintainer"
}
