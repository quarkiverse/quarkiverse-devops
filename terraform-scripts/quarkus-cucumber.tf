# Create repository
resource "github_repository" "quarkus_cucumber" {
  name                   = "quarkus-cucumber"
  description            = "Quarkus Cucumber extension"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-cucumber/dev"
  allow_update_branch    = true
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["quarkus-extension"]
}

resource "github_repository_vulnerability_alerts" "quarkus_cucumber" {
  repository = github_repository.quarkus_cucumber.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_cucumber" {
  name           = "quarkiverse-cucumber"
  description    = "Quarkiverse team for the Cucumber extension"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_cucumber" {
  team_id    = github_team.quarkus_cucumber.id
  repository = github_repository.quarkus_cucumber.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_cucumber" {
  for_each = { for tm in ["stuartwdouglas", "christophd", "bmscomp", "sdenboer", "nh2297"] : tm => tm }
  team_id  = github_team.quarkus_cucumber.id
  username = each.value
  role     = "maintainer"
}
