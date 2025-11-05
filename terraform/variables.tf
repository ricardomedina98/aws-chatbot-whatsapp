# variables.tf

variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
  default     = "whatsapp-chatbot"
}

variable "environment" {
  description = "Entorno de deployment"
  type        = string
  default     = "dev"
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment debe ser dev, staging, o prod."
  }
}

variable "aws_region" {
  description = "Región de AWS"
  type        = string
  default     = "us-east-1"
}

variable "aws_profile" {
  description = "Perfil de AWS a utilizar (opcional)"
  type        = string
  default     = null
}

variable "twilio_account_sid" {
  description = "Twilio Account SID"
  type        = string
  sensitive   = true
}

variable "twilio_auth_token" {
  description = "Twilio Auth Token"
  type        = string
  sensitive   = true
}

variable "lambda_timeout" {
  description = "Timeout de Lambda en segundos"
  type        = number
  default     = 30
}

variable "lambda_memory_size" {
  description = "Memoria de Lambda en MB"
  type        = number
  default     = 128
}

variable "log_retention_days" {
  description = "Días de retención de logs"
  type        = number
  default     = 14
}

# Local values for common tags
locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
    CreatedBy   = "terraform-${var.environment}"
    Component   = "whatsapp-chatbot"
    Timestamp   = timestamp()
  }
}
