variable "host_os" {
  type        = string
  description = "Description of the host operating system"
}

variable "vault_token" {
  description = "Vault toke for authentication"
  type        = string
  sensitive  = true
}
