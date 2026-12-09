# Create repository
resource "github_repository" "quarkus_opentelemetry_exporter" {
  name                   = "quarkus-opentelemetry-exporter"
  description            = "Quarkus extensions related with additional OpenTelemetry exporters"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-opentelemetry-exporter/dev"
  allow_update_branch    = true
  allow_merge_commit     = true
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["quarkus-extension"]
}

resource "github_repository_vulnerability_alerts" "quarkus_opentelemetry_exporter" {
  repository = github_repository.quarkus_opentelemetry_exporter.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_opentelemetry_exporter" {
  name           = "quarkiverse-opentelemetry-exporter"
  description    = "opentelemetry-exporter team"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_opentelemetry_exporter" {
  team_id    = github_team.quarkus_opentelemetry_exporter.id
  repository = github_repository.quarkus_opentelemetry_exporter.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_opentelemetry_exporter" {
  for_each = { for tm in ["brunobat"] : tm => tm }
  team_id  = github_team.quarkus_opentelemetry_exporter.id
  username = each.value
  role     = "maintainer"
}