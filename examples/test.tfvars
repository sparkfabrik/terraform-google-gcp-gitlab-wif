name                           = "MyAwesomeWif"
gcp_project_id                 = "my-gcp-project-id"
gcp_service_account_account_id = "my-wif-service-account"
gcp_service_account_project_id = "my-gcp-project-id"
gitlab_project_ids             = [42]
gitlab_instance_url            = "https://my.gitlab.com"
secret_gcp_project_id          = "my-gcp-secret-project-id"
secret_names = [
  "my-secret-1",
  "my-secret-2",
]
gitlab_refs                                = ["main"]
gitlab_ref_type                            = "branch"
gitlab_environments                        = ["production"]
gitlab_gcp_wif_variables_environment_scope = "production"
