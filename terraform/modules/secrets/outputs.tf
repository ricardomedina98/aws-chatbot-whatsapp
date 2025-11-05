# modules/secrets/outputs.tf

output "secret_arn" {
  description = "ARN del secreto de Twilio"
  value       = aws_secretsmanager_secret.twilio_credentials.arn
}

output "secret_name" {
  description = "Nombre del secreto de Twilio"
  value       = aws_secretsmanager_secret.twilio_credentials.name
}

output "secret_id" {
  description = "ID del secreto de Twilio"
  value       = aws_secretsmanager_secret.twilio_credentials.id
}
