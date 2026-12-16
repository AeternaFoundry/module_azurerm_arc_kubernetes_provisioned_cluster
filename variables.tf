variable "arc_kubernetes_provisioned_clusters" {
  description = <<EOT
Map of arc_kubernetes_provisioned_clusters, attributes below
Required:
    - location
    - name
    - resource_group_name
    - identity (block):
        - type (required)
Optional:
    - arc_agent_auto_upgrade_enabled
    - arc_agent_desired_version
    - tags
    - azure_active_directory (block):
        - admin_group_object_ids (optional)
        - azure_rbac_enabled (optional)
        - tenant_id (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location                       = string
    name                           = string
    resource_group_name            = string
    arc_agent_auto_upgrade_enabled = optional(bool)
    arc_agent_desired_version      = optional(string)
    tags                           = optional(map(string))
    identity = object({
      type = string
    })
    azure_active_directory = optional(object({
      admin_group_object_ids = optional(list(string))
      azure_rbac_enabled     = optional(bool)
      tenant_id              = optional(string)
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_provisioned_clusters : (
        can(regex("^[-_a-zA-Z0-9]{1,260}$", v.name))
      )
    ])
    error_message = "The name of Arc Kubernetes Provisioned Cluster can only include alphanumeric characters, underscores, hyphens, has a maximum length of 260 characters, and must be unique."
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_provisioned_clusters : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_provisioned_clusters : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_provisioned_clusters : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_provisioned_clusters : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_provisioned_clusters : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_provisioned_clusters : (
        contains(["SystemAssigned"], v.identity.type)
      )
    ])
    error_message = "must be one of: \"SystemAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_provisioned_clusters : (
        v.azure_active_directory == null || (v.azure_active_directory.admin_group_object_ids == null || (alltrue([for x in v.azure_active_directory.admin_group_object_ids : can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", x))])))
      )
    ])
    error_message = "must be a valid UUID"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_provisioned_clusters : (
        v.azure_active_directory == null || (v.azure_active_directory.tenant_id == null || (can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", v.azure_active_directory.tenant_id))))
      )
    ])
    error_message = "must be a valid UUID"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_provisioned_clusters : (
        v.arc_agent_desired_version == null || (length(v.arc_agent_desired_version) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_provisioned_clusters : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

