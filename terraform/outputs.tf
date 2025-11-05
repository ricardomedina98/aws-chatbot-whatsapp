# outputs.tf

# Sprint 1 - Outputs implementados
output "secret_name" {
  description = "Nombre del secreto en Secrets Manager"
  value       = module.secrets.secret_name
  sensitive   = true
}

output "secret_arn" {
  description = "ARN del secreto en Secrets Manager"
  value       = module.secrets.secret_arn
}

output "lambda_role_arn" {
  description = "ARN del rol de Lambda"
  value       = module.iam.lambda_role_arn
}

# Sprint 2 - Outputs pendientes (comentados)
# output "api_gateway_url" {
#   description = "URL del webhook de API Gateway"
#   value       = module.api_gateway.webhook_url
# }

# output "lambda_function_name" {
#   description = "Nombre de la función Lambda"
#   value       = module.lambda.function_name
# }

# output "lambda_function_arn" {
#   description = "ARN de la función Lambda"
#   value       = module.lambda.function_arn
# }

# output "cloudwatch_log_group" {
#   description = "Nombre del grupo de logs de CloudWatch"
#   value       = module.cloudwatch.log_group_name
# }
