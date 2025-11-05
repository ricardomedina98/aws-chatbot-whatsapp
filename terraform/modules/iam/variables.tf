# modules/iam/variables.tf

variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
}

variable "environment" {
  description = "Entorno de deployment"
  type        = string
}

variable "secret_arn" {
  description = "ARN del secreto de Secrets Manager"
  type        = string
}

variable "tags" {
  description = "Tags comunes para todos los recursos"
  type        = map(string)
  default     = {}
}
