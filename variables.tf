variable "stream_analytics_output_blobs" {
  description = <<EOT
Map of stream_analytics_output_blobs, attributes below
Required:
    - date_format
    - name
    - path_pattern
    - resource_group_name
    - storage_account_name
    - storage_container_name
    - stream_analytics_job_name
    - time_format
    - serialization (block):
        - encoding (optional)
        - field_delimiter (optional)
        - format (optional)
        - type (required)
Optional:
    - authentication_mode
    - batch_max_wait_time
    - batch_min_rows
    - blob_write_mode
    - storage_account_key
    - storage_account_key_key_vault_id (with storage_account_key_key_vault_secret_name, reads storage_account_key from Key Vault instead)
    - storage_account_key_key_vault_secret_name (with storage_account_key_key_vault_id, reads storage_account_key from Key Vault instead)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    date_format                               = string
    name                                      = string
    path_pattern                              = string
    resource_group_name                       = string
    storage_account_name                      = string
    storage_container_name                    = string
    stream_analytics_job_name                 = string
    time_format                               = string
    authentication_mode                       = optional(string)
    batch_max_wait_time                       = optional(string)
    batch_min_rows                            = optional(number)
    blob_write_mode                           = optional(string)
    storage_account_key                       = optional(string)
    storage_account_key_key_vault_id          = optional(string)
    storage_account_key_key_vault_secret_name = optional(string)
    serialization = object({
      encoding        = optional(string)
      field_delimiter = optional(string)
      format          = optional(string)
      type            = string
    })
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_output_blobs : (
        (v.storage_account_key_key_vault_id == null) == (v.storage_account_key_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both storage_account_key_key_vault_id and storage_account_key_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_output_blobs : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_output_blobs : (
        length(v.stream_analytics_job_name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_output_blobs : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_output_blobs : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_output_blobs : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_output_blobs : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_output_blobs : (
        length(v.date_format) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_output_blobs : (
        length(v.storage_account_name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_output_blobs : (
        length(v.storage_container_name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_output_blobs : (
        length(v.time_format) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_output_blobs : (
        contains(["Avro", "Csv", "Json", "Parquet"], v.serialization.type)
      )
    ])
    error_message = "must be one of: \"Avro\", \"Csv\", \"Json\", \"Parquet\""
  }
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_output_blobs : (
        v.serialization.field_delimiter == null || (contains([" ", ",", "\t", "|", ";"], v.serialization.field_delimiter))
      )
    ])
    error_message = "must be one of: \" \", \",\", \"\\t\", \"|\", \";\""
  }
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_output_blobs : (
        v.serialization.encoding == null || (contains(["UTF8"], v.serialization.encoding))
      )
    ])
    error_message = "must be one of: \"UTF8\""
  }
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_output_blobs : (
        v.serialization.format == null || (contains(["Array", "LineSeparated"], v.serialization.format))
      )
    ])
    error_message = "must be one of: \"Array\", \"LineSeparated\""
  }
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_output_blobs : (
        v.authentication_mode == null || (contains(["ConnectionString", "Msi"], v.authentication_mode))
      )
    ])
    error_message = "must be one of: \"ConnectionString\", \"Msi\""
  }
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_output_blobs : (
        v.batch_max_wait_time == null || (can(regex("[0-9]{2}:[0-9]{2}:[0-9]{2}", v.batch_max_wait_time)))
      )
    ])
    error_message = "must have the following format hh:mm:ss"
  }
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_output_blobs : (
        v.batch_min_rows == null || (v.batch_min_rows >= 0 && v.batch_min_rows <= 1000000)
      )
    ])
    error_message = "must be between 0 and 1000000"
  }
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_output_blobs : (
        v.storage_account_key == null || (length(v.storage_account_key) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_output_blobs : (
        v.blob_write_mode == null || (contains(["Append", "Once"], v.blob_write_mode))
      )
    ])
    error_message = "must be one of: \"Append\", \"Once\""
  }
}

