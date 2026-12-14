# Fetch  GitLab groups path, if needed
data "gitlab_group" "this" {
  for_each = length(var.gitlab_group_ids) > 0 ? toset([for id in var.gitlab_group_ids : tostring(id)]) : []

  group_id = tonumber(each.value)
}

# Resolve GitLab user logins to immutable numeric user IDs.
# IDs (not logins) are used in the WIF attribute condition so access cannot be
# transferred by renaming or reclaiming a username.
data "gitlab_user" "this" {
  for_each = toset(var.gitlab_user_logins)

  username = each.value
}

# GitLab group and project variables for Workload Identity Federation
# Group variables if `var.gitlab_group_id` is provided
resource "gitlab_group_variable" "gcp_wif_project_id" {
  for_each = local.gitlab_group_variables_enabled ? toset([for id in var.gitlab_group_ids : tostring(id)]) : []

  group             = tonumber(each.value)
  key               = var.gitlab_gcp_wif_project_id_variable_name
  value             = data.google_project.project.number
  description       = local.gitlab_variables_description
  protected         = false
  masked            = false
  environment_scope = var.gitlab_gcp_wif_variables_environment_scope
}

resource "gitlab_group_variable" "gcp_wif_pool" {
  for_each = local.gitlab_group_variables_enabled ? toset([for id in var.gitlab_group_ids : tostring(id)]) : []

  group             = tonumber(each.value)
  key               = var.gitlab_gcp_wif_pool_variable_name
  value             = google_iam_workload_identity_pool.this.workload_identity_pool_id
  description       = local.gitlab_variables_description
  protected         = false
  masked            = false
  environment_scope = var.gitlab_gcp_wif_variables_environment_scope
}

resource "gitlab_group_variable" "gcp_wif_provider" {
  for_each = local.gitlab_group_variables_enabled ? toset([for id in var.gitlab_group_ids : tostring(id)]) : []

  group             = tonumber(each.value)
  key               = var.gitlab_gcp_wif_provider_variable_name
  value             = google_iam_workload_identity_pool_provider.this.workload_identity_pool_provider_id
  description       = local.gitlab_variables_description
  protected         = false
  masked            = false
  environment_scope = var.gitlab_gcp_wif_variables_environment_scope
}

resource "gitlab_group_variable" "gcp_wif_service_account_email" {
  for_each = local.gitlab_group_variables_enabled ? toset([for id in var.gitlab_group_ids : tostring(id)]) : []

  group             = tonumber(each.value)
  key               = var.gitlab_gcp_wif_service_account_email_variable_name
  value             = local.sa_email
  description       = local.gitlab_variables_description
  protected         = false
  masked            = false
  environment_scope = var.gitlab_gcp_wif_variables_environment_scope
}

resource "gitlab_group_variable" "gitlab_variables_additional" {
  for_each = local.gitlab_group_variables_enabled ? {
    for key, val in local.gitlab_variables_additional_final : key => val if val.gitlab_resource_type == local.group_resource_suffix
  } : {}

  group             = each.value.gitlab_resource_id
  key               = each.value.key
  value             = each.value.value
  description       = each.value.description
  protected         = each.value.protected
  masked            = each.value.masked
  environment_scope = each.value.environment_scope
  variable_type     = each.value.variable_type
}

# Project variables if `var.gitlab_project_id` is provided
resource "gitlab_project_variable" "gcp_wif_project_id" {
  for_each = local.gitlab_project_variables_enabled ? toset([for id in var.gitlab_project_ids : tostring(id)]) : []

  project           = tonumber(each.value)
  key               = var.gitlab_gcp_wif_project_id_variable_name
  value             = data.google_project.project.number
  description       = local.gitlab_variables_description
  protected         = false
  masked            = false
  environment_scope = var.gitlab_gcp_wif_variables_environment_scope
}

resource "gitlab_project_variable" "gcp_wif_pool" {
  for_each = local.gitlab_project_variables_enabled ? toset([for id in var.gitlab_project_ids : tostring(id)]) : []

  project           = tonumber(each.value)
  key               = var.gitlab_gcp_wif_pool_variable_name
  value             = google_iam_workload_identity_pool.this.workload_identity_pool_id
  description       = local.gitlab_variables_description
  protected         = false
  masked            = false
  environment_scope = var.gitlab_gcp_wif_variables_environment_scope
}

resource "gitlab_project_variable" "gcp_wif_provider" {
  for_each = local.gitlab_project_variables_enabled ? toset([for id in var.gitlab_project_ids : tostring(id)]) : []

  project           = tonumber(each.value)
  key               = var.gitlab_gcp_wif_provider_variable_name
  value             = google_iam_workload_identity_pool_provider.this.workload_identity_pool_provider_id
  description       = local.gitlab_variables_description
  protected         = false
  masked            = false
  environment_scope = var.gitlab_gcp_wif_variables_environment_scope
}

resource "gitlab_project_variable" "gcp_wif_service_account_email" {
  for_each = local.gitlab_project_variables_enabled ? toset([for id in var.gitlab_project_ids : tostring(id)]) : []

  project           = tonumber(each.value)
  key               = var.gitlab_gcp_wif_service_account_email_variable_name
  value             = local.sa_email
  description       = local.gitlab_variables_description
  protected         = false
  masked            = false
  environment_scope = var.gitlab_gcp_wif_variables_environment_scope
}

resource "gitlab_project_variable" "gitlab_variables_additional" {
  for_each = local.gitlab_project_variables_enabled ? {
    for key, val in local.gitlab_variables_additional_final : key => val if val.gitlab_resource_type == local.project_resource_suffix
  } : {}

  project           = each.value.gitlab_resource_id
  key               = each.value.key
  value             = each.value.value
  description       = each.value.description
  protected         = each.value.protected
  masked            = each.value.masked
  environment_scope = each.value.environment_scope
  variable_type     = each.value.variable_type
}
