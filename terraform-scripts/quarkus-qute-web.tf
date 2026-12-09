# Create repository
resource "github_repository" "quarkus_qute_web" {
  name                   = "quarkus-qute-web"
  description            = "Automatically expose Qute templates via HTTP"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-qute-web/dev"
  allow_update_branch    = true
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["quarkus-extension", "qute"]
}

resource "github_repository_vulnerability_alerts" "quarkus_qute_web" {
  repository = github_repository.quarkus_qute_web.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_qute_web" {
  name           = "quarkiverse-qute-web"
  description    = "qute-web team"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_qute_web" {
  team_id    = github_team.quarkus_qute_web.id
  repository = github_repository.quarkus_qute_web.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_qute_web" {
  for_each = { for tm in ["mkouba", "ia3andy"] : tm => tm }
  team_id  = github_team.quarkus_qute_web.id
  username = each.value
  role     = "maintainer"
}
