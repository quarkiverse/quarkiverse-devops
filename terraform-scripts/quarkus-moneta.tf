# Create repository
resource "github_repository" "quarkus_moneta" {
  name                   = "quarkus-moneta"
  description            = "Integrate JavaMoney (JSR 354) into Quarkus for JDK and native builds."
  homepage_url           = "https://javamoney.github.io/ri.html"
  allow_update_branch    = true
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["quarkus-extension", "javamoney", "jsr354", "currency"]
}

resource "github_repository_vulnerability_alerts" "quarkus_moneta" {
  repository = github_repository.quarkus_moneta.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_moneta" {
  name           = "quarkiverse-moneta"
  description    = "moneta team"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_moneta" {
  team_id    = github_team.quarkus_moneta.id
  repository = github_repository.quarkus_moneta.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_moneta" {
  for_each = { for tm in ["andlinger", "holzleitner", "melloware"] : tm => tm }
  team_id  = github_team.quarkus_moneta.id
  username = each.value
  role     = "maintainer"
}
