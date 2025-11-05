# main.tf

# Módulo de Secrets Manager
module "secrets" {
  source = "./modules/secrets"

  project_name        = var.project_name
  environment         = var.environment
  twilio_account_sid  = var.twilio_account_sid
  twilio_auth_token   = var.twilio_auth_token
  tags                = local.common_tags
}

# Módulo de IAM
module "iam" {
  source = "./modules/iam"

  project_name = var.project_name
  environment  = var.environment
  secret_arn   = module.secrets.secret_arn
  tags         = local.common_tags

  depends_on = [module.secrets]
}

# TODO: Módulos para Sprint 2
# module "lambda" {
#   source = "./modules/lambda"
#   # configuración pendiente
# }

# module "cloudwatch" {
#   source = "./modules/cloudwatch"
#   # configuración pendiente
# }

# module "api_gateway" {
#   source = "./modules/api_gateway"
#   # configuración pendiente
# }
