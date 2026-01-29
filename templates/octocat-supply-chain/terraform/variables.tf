variable "environment" {
  description = "Environment name (e.g., staging, production)"
  type        = string
}

variable "app_name" {
  description = "Base name for the application resources"
  type        = string
  default     = "octocat-supply"
}

variable "resource_group_name" {
  description = "Name of the Azure resource group"
  type        = string
}

variable "acr_name" {
  description = "Name of the Azure Container Registry"
  type        = string
}

variable "acr_resource_group_name" {
  description = "Resource group name where ACR is located"
  type        = string
}

variable "image_tag" {
  description = "Docker image tag to deploy"
  type        = string
  default     = "latest"
}
