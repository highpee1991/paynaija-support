variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "principal_object_id" {
  description = "Entra ID object ID of the user accessing Terraform state"
  type        = string
}


variable "github_actions_principal_object_id" {
  description = "Entra ID object ID of the GitHub Actions service principal"
  type        = string
}
