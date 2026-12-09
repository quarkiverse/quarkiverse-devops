# Create repository
resource "github_repository" "quarkus_operator_sdk" {
  name                   = "quarkus-operator-sdk"
  description            = "Quarkus Extension to create Kubernetes Operators in Java using the Java Operator SDK (https://github.com/java-operator-sdk/java-operator-sdk) project"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-operator-sdk/dev/index.html"
  allow_update_branch    = false
  allow_merge_commit     = false
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  has_projects           = true
  #has_discussions        = true

  topics = ["kubernetes", "sdk", "operator", "quarkus-extension"]

  # Do not use the template below in new repositories. This is kept for backward compatibility with existing repositories
  template {
    owner      = "quarkiverse"
    repository = "quarkiverse-template"
  }
}

resource "github_repository_vulnerability_alerts" "quarkus_operator_sdk" {
  repository = github_repository.quarkus_operator_sdk.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_operator_sdk" {
  name           = "quarkiverse-operator-sdk"
  description    = "Quarkiverse team for the operator-sdk extension"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_operator_sdk" {
  team_id    = github_team.quarkus_operator_sdk.id
  repository = github_repository.quarkus_operator_sdk.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_operator_sdk" {
  for_each = { for tm in ["metacosm", "xstefank"] : tm => tm }
  team_id  = github_team.quarkus_operator_sdk.id
  username = each.value
  role     = "maintainer"
}

# Add admin users
resource "github_repository_collaborator" "quarkus_operator_sdk" {
  for_each   = { for tm in ["metacosm", "xstefank"] : tm => tm }
  repository = github_repository.quarkus_operator_sdk.name
  username   = each.value
  permission = "admin"
}
