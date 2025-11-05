# modules/secrets/main.tf

# Secrets Manager secret para credenciales de Twilio
resource "aws_secretsmanager_secret" "twilio_credentials" {
  name        = "${var.project_name}-${var.environment}-twilio-credentials"
  description = "Credenciales de Twilio para el chatbot de WhatsApp"

  # Opcional: Configurar rotación automática
  # rotation_rules {
  #   automatically_after_days = 30
  # }

  tags = merge(var.tags, {
    Name        = "${var.project_name}-${var.environment}-twilio-credentials"
    SecretType  = "twilio-credentials"
  })
}

# Secret version con los valores de Twilio
resource "aws_secretsmanager_secret_version" "twilio_credentials" {
  secret_id = aws_secretsmanager_secret.twilio_credentials.id
  
  secret_string = jsonencode({
    TWILIO_ACCOUNT_SID = var.twilio_account_sid
    TWILIO_AUTH_TOKEN  = var.twilio_auth_token
  })

  lifecycle {
    ignore_changes = [secret_string]
  }
}
