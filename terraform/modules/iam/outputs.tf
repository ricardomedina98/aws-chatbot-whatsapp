# modules/iam/outputs.tf

output "lambda_role_arn" {
  description = "ARN del rol de Lambda"
  value       = aws_iam_role.lambda_role.arn
}

output "lambda_role_name" {
  description = "Nombre del rol de Lambda"
  value       = aws_iam_role.lambda_role.name
}
