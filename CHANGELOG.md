# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres
to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.7.0] - 2026-12-14

[Compare with previous version](https://github.com/sparkfabrik/terraform-google-gcp-gitlab-wif/compare/1.6.0...1.7.0)

### Added

- Add a `gitlab_gcp_wif_variables_environment_scope` variable (default `"*"`) that sets the GitLab environment scope of the standard `GCP_WIF_*` project and group variables.

## [1.6.0] - 2026-12-14

[Compare with previous version](https://github.com/sparkfabrik/terraform-google-gcp-gitlab-wif/compare/1.5.0...1.6.0)

### Added

- Add a `gitlab_environments` variable that limits WIF authentication to jobs declaring one of the listed GitLab deployment environments, AND'd onto the condition like `gitlab_refs`.
- Add `attribute.environment` to the default WIF provider attribute mapping, set to an empty string for jobs without an environment.

### Changed

- Accept `null` for `gcp_workload_identity_pool_provider_attribute_mapping` and use the module default mapping in that case.

## [1.5.0] - 2026-08-27

[Compare with previous version](https://github.com/sparkfabrik/terraform-google-gcp-gitlab-wif/compare/1.4.0...1.5.0)

### Added

- Add an optional `variable_type` field (default `"env_var"`) to the `gitlab_variables_additional` object type, plumbed through to both the `gitlab_project_variable` and `gitlab_group_variable` additional-variable resources. Set it to `"file"` to create a File-type variable, where GitLab writes the value to a temporary file and exposes its path to the job. A validation rejects any other value. The default matches GitLab's implicit variable type, so existing consumers are unchanged.

## [1.4.0] - 2026-08-26

[Compare with previous version](https://github.com/sparkfabrik/terraform-google-gcp-gitlab-wif/compare/1.3.0...1.4.0)

### Added

- Add an optional `environment_scope` field (default `"*"`) to the `gitlab_variables_additional` object type, plumbed through to both the `gitlab_project_variable` and `gitlab_group_variable` additional-variable resources. The default `"*"` matches GitLab's implicit default scope, so existing consumers are unchanged.
- Add an optional `key` field to the `gitlab_variables_additional` object type. The GitLab variable name defaults to the map key; setting `key` overrides it, turning the map key into a stable label. This lets a consumer declare the same variable name at multiple environment scopes (e.g. one entry per cluster environment) by using distinct map keys with the same `key`. A validation rejects duplicate (name, environment_scope) pairs. Entries without a `key` override keep their previous resource addresses, so existing consumers see no plan changes.

## [1.3.0] - 2026-06-10

[Compare with previous version](https://github.com/sparkfabrik/terraform-google-gcp-gitlab-wif/compare/1.2.0...1.3.0)

### Added

- Add `gitlab_refs` and `gitlab_ref_type` variables to gate WIF authentication on the GitLab pipeline ref. `gitlab_refs` accepts branch or tag names and adds an `attribute.ref=="<ref>"` term (OR'd across the list); `gitlab_ref_type` optionally adds `attribute.ref_type=="branch"|"tag"`. The ref gate is AND'd onto the existing user/project/group condition, so a token is accepted only when the pipeline ran on one of the listed refs in addition to any other filter. This binds federation to the intended execution context (for example a dedicated automation trigger branch), so a principal that can otherwise authenticate cannot mint credentials from an arbitrary ref. Both default to empty/null (no ref term, condition unchanged). `attribute.ref` and `attribute.ref_type` are already mapped from `assertion.ref` / `assertion.ref_type` by the default attribute mapping.

## [1.2.0] - 2026-05-27

[Compare with previous version](https://github.com/sparkfabrik/terraform-google-gcp-gitlab-wif/compare/1.1.0...1.2.0)

### Added

- Add `gitlab_user_logins` and `gitlab_user_ids` variables to restrict WIF authentication to specific GitLab users. `gitlab_user_logins` accepts usernames and resolves them to immutable numeric user IDs at plan time via the GitLab API (`data.gitlab_user`); `gitlab_user_ids` accepts numeric IDs directly for environments without GitLab API access. When both are set, the resulting ID set is the union. The WIF attribute condition matches on `attribute.user_id` (mapped from `assertion.user_id` by default), which is immutable, so this prevents access from being silently transferred if a username is renamed or freed and reclaimed by another user. A per-user `principalSet` (`attribute.user_id/<id>`) is emitted for each matching user, so the IAM binding self-documents the user gate.
- Add `gitlab_user_filter_logic` variable controlling how the user filter combines with project/group filters: `and` (default) restricts authentication to tokens that match BOTH a source filter AND a user; `or` lets the listed users authenticate from any project/group (trusted-user bypass).
- Add `attribute.user_id` (`assertion.user_id`) and `attribute.user_login` (`assertion.user_login`) to the default WIF provider attribute mapping.
- Add `use_legacy_pool_provider_id_format` variable to opt back into the pre-1.0.0 pool and provider ID layout (`pool-{name}-{hex}`, `provider-{name}-{hex}`). Default remains the 1.0.0+ layout (`pool-{hex}-{name}`, `provider-{hex}-{name}`). This is intended as an escape hatch for deployments created before 1.0.0 that want to upgrade past 1.0.0 without destroying and recreating the pool, provider, IAM binding, and related GitLab CI/CD variables. See [UPGRADING.md](UPGRADING.md).

## [1.1.0] - 2026-05-26

[Compare with previous version](https://github.com/sparkfabrik/terraform-google-gcp-gitlab-wif/compare/1.0.0...1.1.0)

### Added

- Add `gcp_service_account_account_id` and `gcp_service_account_project_id` variables to support explicit, caller-controlled service account creation within the module. This allows callers to specify both the service account name and the target GCP project, removing the need to create the service account outside the module.

### Fixed

- Clarify the description of `gcp_existing_service_account_account_id` to indicate that it expects a GCP service account ID (e.g., `my-service-account`), not an email address.
- Add explicit `project` to `data.google_service_account` lookup for deterministic behavior.
- Remove invalid `version` argument from VCS source in example.

## [1.0.0] - 2026-05-20

[Compare with previous version](https://github.com/sparkfabrik/terraform-google-gcp-gitlab-wif/compare/0.9.1...1.0.0)

### :warning: Breaking change

The workload identity pool and provider IDs now place the random hex suffix at the **beginning** of the identifier (e.g., `pool-a1b2c3d4-myname` instead of `pool-myname-a1b2c3d4`). This prevents the random part from being truncated when `var.name` is long, which could cause ID collisions.

**Upgrading will destroy and recreate the pool, provider, their module-managed IAM binding (`workloadIdentityUser`), and the related GitLab CI/CD variables.** These are pure configuration resources (identity federation settings), no data loss is involved. The service account itself and any IAM roles granted to it on other GCP resources are **not affected**.

See [UPGRADING.md](UPGRADING.md) for details.

### Changed

- Move random hex prefix before `var.name` in pool and provider IDs to avoid collisions caused by truncation.

## [0.9.1] - 2026-05-13

[Compare with previous version](https://github.com/sparkfabrik/terraform-google-gcp-gitlab-wif/compare/0.9.0...0.9.1)

### Fixed

- Fix group path matching in CEL expression to prevent unintended access from groups sharing a common prefix (e.g., `my-group-other` matching when only `my-group` was intended). The expression now uses both `startsWith("path/")` and exact match (`== "path"`) to correctly scope access to the intended group and its subgroups.
- Fix `attribute_condition` to include `groups_attribute_condition` when `gitlab_group_static_full_paths` is used without `gitlab_group_ids`.

## [0.9.0] - 2026-02-19

[Compare with previous version](https://github.com/sparkfabrik/terraform-google-gcp-gitlab-wif/compare/0.8.1...0.9.0)

- Add `gitlab_group_static_full_paths` variable to allow users to specify static GitLab group paths for access control without querying the GitLab API. The list of group paths provided in `gitlab_group_static_full_paths` will be merged with the group paths obtained from `gitlab_group_ids` (if any) to create the final attribute condition for group access.

## [0.8.1] - 2026-02-18

[Compare with previous version](https://github.com/sparkfabrik/terraform-google-gcp-gitlab-wif/compare/0.8.0...0.8.1)

- Fix the output `gitlab_variables` to use consistent values.

## [0.8.0] - 2026-02-18

[Compare with previous version](https://github.com/sparkfabrik/terraform-google-gcp-gitlab-wif/compare/0.7.0...0.8.0)

- Add `gitlab_gcp_wif_variables_enabled` variable to allow users to enable or disable the creation of GitLab variables for the GCP WIF configuration.

## [0.7.0] - 2026-02-17

[Compare with previous version](https://github.com/sparkfabrik/terraform-google-gcp-gitlab-wif/compare/0.6.0...0.7.0)

- Allow empty lists for `gitlab_group_ids` **and** `gitlab_project_ids` variables to create a Workload Identity Pool that allows access from the entire GitLab instance. **Pay attention**: if both `gitlab_group_ids` and `gitlab_project_ids` are empty, the module will not create any GitLab variables. You can use the `gitlab_variables` output to configure the necessary variables in your GitLab instance.
- Rename the output `principal_set` to `principals` to better reflect its content, which includes both principal sets for specific groups and projects as well as an instance-wide principal if no specific groups or projects are defined.

## [0.6.0] - 2025-09-24

[Compare with previous version](https://github.com/sparkfabrik/terraform-google-gcp-gitlab-wif/compare/0.5.0...0.6.0)

- Remove useless `gcp_existing_service_account_project_id` variable, as the project ID is optional in the `google_service_account` data source.

## [0.5.0] - 2025-05-30

[Compare with previous version](https://github.com/sparkfabrik/terraform-google-gcp-gitlab-wif/compare/0.4.0...0.5.0)

### :warning: Breaking change

The variables `gitlab_group_id` and `gitlab_project_id` have been renamed to `gitlab_group_ids` and `gitlab_project_ids` and the type has been changed from `string` to `list(string)`. This allows for multiple group and project IDs to be specified.

You can update your configuration simply by changing the variable names and wrapping the existing values in a list, like this:

**From:**

```hcl
module "example" {
  source  = "github.com/sparkfabrik/terraform-google-gcp-gitlab-wif?ref=main"
  version = ">= 0.1.0"

  name              = "My Workload Identity Federation"
  gcp_project_id    = "awesome-gcp-project"
  gitlab_project_id = 42
}
```

**To:**

```hcl
module "example" {
  source  = "github.com/sparkfabrik/terraform-google-gcp-gitlab-wif?ref=main"
  version = ">= 0.1.0"

  name               = "My Workload Identity Federation"
  gcp_project_id     = "awesome-gcp-project"
  gitlab_project_ids = [42]
}
```

### Added

- You can add GitLab groups and projects together with the same module, allowing for more flexibility in managing multiple GitLab groups and projects usint the same OIDC provider configuration.

### Changed

- Change the variables `gitlab_group_id` and `gitlab_project_id` to `gitlab_group_ids` and `gitlab_project_ids`, allowing for multiple group and project IDs to be specified.

## [0.4.0] - 2025-05-29

[Compare with previous version](https://github.com/sparkfabrik/terraform-google-gcp-gitlab-wif/compare/0.3.1...0.4.0)

### :warning: Breaking change

The default attribute mapping for `google.subject` has changed, see below. Consider updating your configuration accordingly.

### Added

- Add `gcp_workload_identity_pool_provider_attribute_mapping` to allow customization of the attribute mapping for the GCP Workload Identity Pool Provider.

### Changed

- Change the default attribute mapping for the GCP Workload Identity Pool Provider from `google.subject = assertion.sub` to `google.subject = assertion.user_email+"::"+assertion.project_id+"::"+assertion.job_id`. This prevents issues with very long branch names (`assertion.sub` contains the branch name, see [here](https://docs.gitlab.com/ci/secrets/id_token_authentication/#token-payload) for more details) and could be useful for Audit Logs and other purposes.

## [0.3.1] - 2025-05-29

[Compare with previous version](https://github.com/sparkfabrik/terraform-google-gcp-gitlab-wif/compare/0.3.0...0.3.1)

### Changed

- Change `google_service_account_iam_binding` to `google_service_account_iam_member` for the role `roles/iam.workloadIdentityUser` to the desired service account to avoid issues with multiple bindings for the same role (e.g., when using the Workload Identity Federation for GKE clusters).

## [0.3.0] - 2025-05-29

[Compare with previous version](https://github.com/sparkfabrik/terraform-google-gcp-gitlab-wif/compare/0.2.0...0.3.0)

### Added

- Add `gitlab_variables_additional` variable to allow users to add additional custom GitLab variables in project or group where the module is used.

## [0.2.0] - 2025-05-28

[Compare with previous version](https://github.com/sparkfabrik/terraform-google-gcp-gitlab-wif/compare/0.1.0...0.2.0)

### Added

- Add `gitlab_variables_description` variable to provide a description for GitLab variables.
- Add `gitlab_variables_description_manager_name` variable to customize the manager name in GitLab variable descriptions (`gitlab_variables_description`).

## [0.1.0] - 2025-05-28

- First release.
