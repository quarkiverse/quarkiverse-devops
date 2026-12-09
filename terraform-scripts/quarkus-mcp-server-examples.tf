# Create repository
resource "github_repository" "quarkus_mcp_servers" {
  name                   = "quarkus-mcp-server-examples"
  description            = "Model Context Protocol Servers in Quarkus"
  homepage_url           = "https://docs.quarkiverse.io/quarkus-mcp-server-examples/dev"
  allow_update_branch    = true
  archive_on_destroy     = true
  delete_branch_on_merge = true
  has_issues             = true
  topics                 = ["mcp", "quarkus-app"]
}

resource "github_repository_vulnerability_alerts" "quarkus_mcp_servers" {
  repository = github_repository.quarkus_mcp_servers.name
  enabled    = true
}

# Create team
resource "github_team" "quarkus_mcp_servers" {
  name           = "quarkiverse-mcp-server-examples"
  description    = "mcp-servers team"
  privacy        = "closed"
  parent_team_id = data.github_team.quarkiverse_members.id
}

# Add team to repository
resource "github_team_repository" "quarkus_mcp_servers" {
  team_id    = github_team.quarkus_mcp_servers.id
  repository = github_repository.quarkus_mcp_servers.name
  permission = "push"
}

# Add users to the team
resource "github_team_membership" "quarkus_mcp_servers" {
  for_each = { for tm in ["maxandersen"] : tm => tm }
  team_id  = github_team.quarkus_mcp_servers.id
  username = each.value
  role     = "maintainer"
}
