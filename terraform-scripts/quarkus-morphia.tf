# Create repository
resource "github_repository" "quarkus_morphia" {
  name                   = "quarkus-morphia"
  description            = "Quarkus Morphia Extension (MongoDB object-document mapper in Java based on mongodb/mongo-java-driver)"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-morphia/dev"
  allow_update_branch    = true
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["quarkus-extension"]
}

resource "github_repository_vulnerability_alerts" "quarkus_morphia" {
  repository = github_repository.quarkus_morphia.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_morphia" {
  name           = "quarkiverse-morphia"
  description    = "Quarkiverse team for the Morphia extension"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_morphia" {
  team_id    = github_team.quarkus_morphia.id
  repository = github_repository.quarkus_morphia.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_morphia" {
  for_each = { for tm in ["evanchooly"] : tm => tm }
  team_id  = github_team.quarkus_morphia.id
  username = each.value
  role     = "maintainer"
}
