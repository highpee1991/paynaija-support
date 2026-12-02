variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "principal_object_id" {
  description = "Entra ID object ID of the user accessing Terraform state"
  type        = string
}
