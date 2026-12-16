variable "key_vault_certificate_issuers" {
  description = <<EOT
Map of key_vault_certificate_issuers, attributes below
Required:
    - key_vault_id
    - name
    - provider_name
Optional:
    - account_id
    - org_id
    - password
    - password_key_vault_id (with password_key_vault_secret_name, reads password from Key Vault instead)
    - password_key_vault_secret_name (with password_key_vault_id, reads password from Key Vault instead)
    - admin (block):
        - email_address (required)
        - first_name (optional)
        - last_name (optional)
        - phone (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    key_vault_id                   = string
    name                           = string
    provider_name                  = string
    account_id                     = optional(string)
    org_id                         = optional(string)
    password                       = optional(string)
    password_key_vault_id          = optional(string)
    password_key_vault_secret_name = optional(string)
    admin = optional(list(object({
      email_address = string
      first_name    = optional(string)
      last_name     = optional(string)
      phone         = optional(string)
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.key_vault_certificate_issuers : (
        (v.password_key_vault_id == null) == (v.password_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both password_key_vault_id and password_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.key_vault_certificate_issuers : (
        can(regex("^[0-9a-zA-Z-]+$", v.name))
      )
    ])
    error_message = "[from validate.CertificateIssuerName: must match ^[0-9a-zA-Z-]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.key_vault_certificate_issuers : (
        contains(["DigiCert", "GlobalSign", "OneCertV2-PrivateCA", "OneCertV2-PublicCA", "SslAdminV2"], v.provider_name)
      )
    ])
    error_message = "must be one of: \"DigiCert\", \"GlobalSign\", \"OneCertV2-PrivateCA\", \"OneCertV2-PublicCA\", \"SslAdminV2\""
  }
  validation {
    condition = alltrue([
      for k, v in var.key_vault_certificate_issuers : (
        v.org_id == null || (length(v.org_id) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

