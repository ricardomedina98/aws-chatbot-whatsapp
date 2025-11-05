# 📚 Guía de Terraform - Aprendiendo con Ejemplos Prácticos

**Basado en**: Proyecto WhatsApp Chatbot AWS - Sprint 1  
**Metodología**: Aprendizaje práctico con ejemplos reales  
**Fecha**: 2025-07-19

---

## 🎯 Índice de Conceptos

1. [¿Qué es Terraform?](#1-qué-es-terraform)
2. [Arquitectura y Conceptos Básicos](#2-arquitectura-y-conceptos-básicos)
3. [Providers](#3-providers)
4. [Variables](#4-variables)
5. [Resources](#5-resources)
6. [Modules](#6-modules)
7. [Outputs](#7-outputs)
8. [State Management](#8-state-management)
9. [Tags y Metadatos](#9-tags-y-metadatos)
10. [Buenas Prácticas](#10-buenas-prácticas)
11. [Comandos Esenciales](#11-comandos-esenciales)
12. [Ejercicios Prácticos](#12-ejercicios-prácticos)

---

## 1. ¿Qué es Terraform?

### Definición
**Terraform** es una herramienta de **Infrastructure as Code (IaC)** que permite definir, planificar y crear infraestructura de forma declarativa usando archivos de configuración.

### Características Clave:
- ✅ **Declarativo**: Describes el estado final deseado
- ✅ **Multi-cloud**: Funciona con AWS, Azure, GCP, etc.
- ✅ **Plan antes de aplicar**: Ve los cambios antes de ejecutarlos
- ✅ **State tracking**: Rastrea el estado de la infraestructura

### Ejemplo del Proyecto:
```hcl
# En lugar de crear manualmente en AWS Console:
# 1. IAM Role
# 2. Secrets Manager
# 3. Políticas

# Con Terraform defines todo en código:
resource "aws_iam_role" "lambda_role" {
  name = "whatsapp-chatbot-dev-lambda-role"
  # ... configuración
}
```

---

## 2. Arquitectura y Conceptos Básicos

### 🏗️ Estructura de Archivos Terraform

```
terraform/
├── versions.tf     # Providers y versiones
├── variables.tf    # Variables de entrada
├── main.tf         # Configuración principal
├── outputs.tf      # Valores de salida
├── terraform.tfvars # Valores de variables
└── modules/        # Módulos reutilizables
```

### 📝 Lenguaje HCL (HashiCorp Configuration Language)

#### Sintaxis Básica:
```hcl
# Comentario
resource "tipo_recurso" "nombre_local" {
  argumento1 = "valor"
  argumento2 = 123
  
  bloque_anidado {
    sub_argumento = "valor"
  }
}
```

#### Ejemplo Real del Proyecto:
```hcl
# modules/secrets/main.tf
resource "aws_secretsmanager_secret" "twilio_credentials" {
  name        = "${var.project_name}-${var.environment}-twilio-credentials"
  description = "Credenciales de Twilio para el chatbot de WhatsApp"

  tags = merge(var.tags, {
    Name       = "${var.project_name}-${var.environment}-twilio-credentials"
    SecretType = "twilio-credentials"
  })
}
```

---

## 3. Providers

### ¿Qué son los Providers?
Los **providers** son plugins que permiten a Terraform interactuar con APIs de servicios cloud, SaaS, etc.

### Configuración de Provider (versions.tf):
```hcl
terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"  # Registro de provider
      version = "~> 5.0"         # Constrains de versión
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = local.common_tags
  }
}
```

### 🔍 Análisis del Código:
- **`required_version`**: Versión mínima de Terraform
- **`source`**: De dónde descargar el provider
- **`version`**: Constrains de versión (`~> 5.0` = >= 5.0, < 6.0)
- **`default_tags`**: Tags aplicados automáticamente a todos los recursos

### Ventajas de Default Tags:
```hcl
# Sin default_tags tendrías que repetir en cada recurso:
resource "aws_iam_role" "example" {
  name = "role"
  tags = {
    Project     = "whatsapp-chatbot"
    Environment = "dev"
    ManagedBy   = "terraform"
  }
}

# Con default_tags solo defines una vez en el provider
```

---

## 4. Variables

### Tipos de Variables

#### 4.1 Input Variables (variables.tf)
```hcl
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

variable "twilio_account_sid" {
  description = "Twilio Account SID"
  type        = string
  sensitive   = true  # No se muestra en logs
}
```

#### 4.2 Local Values (variables.tf)
```hcl
locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
    CreatedBy   = "sdd-terraform-plan"
    Component   = "whatsapp-chatbot"
  }
}
```

#### 4.3 Uso de Variables
```hcl
# Referenciar input variables
name = var.project_name

# Referenciar locals
tags = local.common_tags

# Interpolación de strings
name = "${var.project_name}-${var.environment}-lambda-role"
```

### 🎯 Tipos de Datos:
```hcl
variable "string_example" {
  type = string
  default = "ejemplo"
}

variable "number_example" {
  type = number
  default = 128
}

variable "bool_example" {
  type = bool
  default = true
}

variable "list_example" {
  type = list(string)
  default = ["item1", "item2"]
}

variable "map_example" {
  type = map(string)
  default = {
    key1 = "value1"
    key2 = "value2"
  }
}
```

### 📂 Archivos de Variables:
```hcl
# terraform.tfvars
project_name = "whatsapp-chatbot"
environment  = "dev"
aws_region   = "us-east-1"
twilio_account_sid = "ACTUAL_SID_VALUE"
```

---

## 5. Resources

### ¿Qué son los Resources?
Los **resources** son los componentes de infraestructura que quieres crear (EC2, S3, IAM, etc.).

### Sintaxis General:
```hcl
resource "provider_resourcetype" "local_name" {
  argument1 = value1
  argument2 = value2
}
```

### Ejemplos del Proyecto:

#### 5.1 IAM Role (modules/iam/main.tf):
```hcl
resource "aws_iam_role" "lambda_role" {
  name = "${var.project_name}-${var.environment}-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-lambda-role"
  })
}
```

#### 5.2 Policy Attachment:
```hcl
resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
  role       = aws_iam_role.lambda_role.name
}
```

#### 5.3 Secrets Manager:
```hcl
resource "aws_secretsmanager_secret" "twilio_credentials" {
  name        = "${var.project_name}-${var.environment}-twilio-credentials"
  description = "Credenciales de Twilio para el chatbot de WhatsApp"

  tags = merge(var.tags, {
    Name        = "${var.project_name}-${var.environment}-twilio-credentials"
    SecretType  = "twilio-credentials"
  })
}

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
```

### 🔍 Conceptos Importantes:

#### Referencias entre Resources:
```hcl
# Un resource puede referenciar otro
role = aws_iam_role.lambda_role.name  # Referencia al name
secret_arn = aws_secretsmanager_secret.twilio_credentials.arn  # Referencia al ARN
```

#### Lifecycle Rules:
```hcl
lifecycle {
  ignore_changes = [secret_string]  # No actualizar si cambia externamente
  create_before_destroy = true      # Crear nuevo antes de eliminar
  prevent_destroy = true            # Prevenir eliminación accidental
}
```

---

## 6. Modules

### ¿Qué son los Modules?
Los **modules** son contenedores reutilizables de recursos de Terraform. Permiten organizar y reutilizar código.

### Estructura de un Module:
```
modules/secrets/
├── main.tf      # Recursos principales
├── variables.tf # Variables de entrada
└── outputs.tf   # Valores de salida
```

### Ejemplo: Module Secrets

#### variables.tf:
```hcl
variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
}

variable "environment" {
  description = "Entorno de deployment"
  type        = string
}

variable "twilio_account_sid" {
  description = "Twilio Account SID"
  type        = string
  sensitive   = true
}
```

#### main.tf:
```hcl
resource "aws_secretsmanager_secret" "twilio_credentials" {
  name        = "${var.project_name}-${var.environment}-twilio-credentials"
  description = "Credenciales de Twilio para el chatbot de WhatsApp"
  
  tags = merge(var.tags, {
    Name       = "${var.project_name}-${var.environment}-twilio-credentials"
    SecretType = "twilio-credentials"
  })
}
```

#### outputs.tf:
```hcl
output "secret_arn" {
  description = "ARN del secreto de Twilio"
  value       = aws_secretsmanager_secret.twilio_credentials.arn
}

output "secret_name" {
  description = "Nombre del secreto de Twilio"
  value       = aws_secretsmanager_secret.twilio_credentials.name
}
```

### Uso del Module (main.tf):
```hcl
module "secrets" {
  source = "./modules/secrets"

  project_name        = var.project_name
  environment         = var.environment
  twilio_account_sid  = var.twilio_account_sid
  twilio_auth_token   = var.twilio_auth_token
  tags                = local.common_tags
}

# Usar outputs del module
module "iam" {
  source = "./modules/iam"
  
  secret_arn = module.secrets.secret_arn  # ← Output del module secrets
}
```

### 🎯 Ventajas de los Modules:
- ✅ **Reutilización**: Usar el mismo código en múltiples lugares
- ✅ **Organización**: Separar lógicamente los recursos
- ✅ **Mantenimiento**: Cambios centralizados
- ✅ **Testing**: Probar módulos independientemente

---

## 7. Outputs

### ¿Qué son los Outputs?
Los **outputs** exponen valores de recursos para usar en otros módulos o para mostrar información importante.

### Sintaxis:
```hcl
output "nombre_output" {
  description = "Descripción del output"
  value       = recurso.atributo
  sensitive   = true  # Opcional: no mostrar en logs
}
```

### Ejemplos del Proyecto:

#### Module Outputs (modules/secrets/outputs.tf):
```hcl
output "secret_arn" {
  description = "ARN del secreto de Twilio"
  value       = aws_secretsmanager_secret.twilio_credentials.arn
}

output "secret_name" {
  description = "Nombre del secreto de Twilio"
  value       = aws_secretsmanager_secret.twilio_credentials.name
}
```

#### Root Outputs (outputs.tf):
```hcl
output "secret_name" {
  description = "Nombre del secreto en Secrets Manager"
  value       = module.secrets.secret_name
  sensitive   = true
}

output "lambda_role_arn" {
  description = "ARN del rol de Lambda"
  value       = module.iam.lambda_role_arn
}
```

### 🔍 Uso de Outputs:
```bash
# Ver todos los outputs
terraform output

# Ver un output específico
terraform output secret_name

# Usar en scripts
SECRET_ARN=$(terraform output -raw secret_arn)
```

---

## 8. State Management

### ¿Qué es el State?
El **state** es un archivo que Terraform usa para rastrear qué recursos ha creado y su configuración actual.

### Archivo State Local:
```
terraform/
├── terraform.tfstate      # Estado actual
├── terraform.tfstate.backup  # Backup del estado anterior
```

### Remote State (Recomendado para producción):
```hcl
# versions.tf
terraform {
  backend "s3" {
    bucket         = "your-terraform-state-bucket"
    key            = "whatsapp-chatbot/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-state-lock"
    encrypt        = true
  }
}
```

### 🎯 Conceptos Importantes:

#### State Lock (.terraform.lock.hcl):
```hcl
# Este archivo asegura que todos usen las mismas versiones
provider "registry.terraform.io/hashicorp/aws" {
  version     = "5.100.0"
  constraints = "~> 5.0"
  hashes = [
    "h1:example-hash",
  ]
}
```

#### Comandos de State:
```bash
# Ver el state
terraform show

# Listar recursos en el state
terraform state list

# Ver detalles de un recurso
terraform state show aws_iam_role.lambda_role

# Importar recurso existente
terraform import aws_iam_role.lambda_role role-name
```

---

## 9. Tags y Metadatos

### Importancia de los Tags:
Los **tags** son metadatos clave-valor que permiten:
- 📊 **Facturación**: Rastrear costos por proyecto
- 🔒 **Seguridad**: Aplicar políticas basadas en tags
- 📋 **Organización**: Clasificar recursos
- 🔍 **Auditoría**: Rastrear origen y propósito

### Implementación en el Proyecto:

#### Tags Comunes (variables.tf):
```hcl
locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
    CreatedBy   = "sdd-terraform-plan"
    Component   = "whatsapp-chatbot"
  }
}
```

#### Aplicación en Provider:
```hcl
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = local.common_tags  # Aplicado automáticamente
  }
}
```

#### Tags Específicos en Resources:
```hcl
resource "aws_secretsmanager_secret" "twilio_credentials" {
  name = "${var.project_name}-${var.environment}-twilio-credentials"
  
  tags = merge(local.common_tags, {
    Name       = "${var.project_name}-${var.environment}-twilio-credentials"
    SecretType = "twilio-credentials"  # Tag específico
  })
}
```

### 🎯 Función merge():
```hcl
# Combina múltiples maps de tags
tags = merge(
  local.common_tags,      # Tags base
  var.additional_tags,    # Tags del módulo
  {
    SpecificTag = "value" # Tags específicos del recurso
  }
)
```

---

## 10. Buenas Prácticas

### 📁 Organización de Archivos:
```
✅ BIEN:
terraform/
├── versions.tf    # Providers
├── variables.tf   # Variables
├── main.tf        # Configuración principal
├── outputs.tf     # Outputs
└── modules/       # Módulos

❌ MAL:
terraform/
└── everything.tf  # Todo en un archivo
```

### 🔒 Seguridad:

#### Variables Sensibles:
```hcl
variable "twilio_auth_token" {
  description = "Twilio Auth Token"
  type        = string
  sensitive   = true  # ← Importante para secretos
}
```

#### Gitignore:
```gitignore
# terraform/.gitignore
*.tfstate
*.tfstate.*
terraform.tfvars  # ← Nunca commitear credenciales
.terraform/
```

#### IAM Least Privilege:
```hcl
# Solo permisos necesarios
resource "aws_iam_role_policy" "secrets_access" {
  policy = jsonencode({
    Statement = [{
      Effect = "Allow"
      Action = ["secretsmanager:GetSecretValue"]
      Resource = var.secret_arn  # Solo este secreto específico
      Condition = {
        StringEquals = {
          "secretsmanager:ResourceTag/Project" = var.project_name
        }
      }
    }]
  })
}
```

### 📝 Naming Conventions:
```hcl
# Recursos: proyecto-entorno-tipo
name = "${var.project_name}-${var.environment}-lambda-role"
# Ejemplo: whatsapp-chatbot-dev-lambda-role

# Variables: descriptive_snake_case
variable "lambda_memory_size" {}

# Locals: descriptive_snake_case
locals {
  common_tags = {}
}
```

### 🔄 Validaciones:
```hcl
variable "environment" {
  type = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment debe ser dev, staging, o prod."
  }
}
```

---

## 11. Comandos Esenciales

### 🚀 Workflow Básico:
```bash
# 1. Inicializar proyecto
terraform init

# 2. Validar sintaxis
terraform validate

# 3. Formatear código
terraform fmt

# 4. Ver plan de cambios
terraform plan

# 5. Aplicar cambios
terraform apply

# 6. Ver state actual
terraform show

# 7. Destruir infraestructura
terraform destroy
```

### 🔧 Comandos Avanzados:
```bash
# Workspaces (múltiples entornos)
terraform workspace list
terraform workspace new staging
terraform workspace select prod

# State management
terraform state list
terraform state show aws_iam_role.lambda_role
terraform state mv old_name new_name

# Import recursos existentes
terraform import aws_iam_role.lambda_role role-name

# Refresh state sin aplicar cambios
terraform refresh

# Plan con archivo de salida
terraform plan -out=plan.tfplan
terraform apply plan.tfplan
```

### 📊 Outputs y Variables:
```bash
# Ver todos los outputs
terraform output

# Output específico
terraform output secret_arn

# Usar output en variable
SECRET_ARN=$(terraform output -raw secret_arn)

# Aplicar con variables específicas
terraform apply -var="environment=staging"

# Usar archivo de variables específico
terraform apply -var-file="staging.tfvars"
```

---

## 12. Ejercicios Prácticos

### 🎯 Ejercicio 1: Crear un Bucket S3
Basándote en los ejemplos del proyecto, crea un módulo para S3:

```
modules/s3/
├── main.tf
├── variables.tf
└── outputs.tf
```

#### Solución:
```hcl
# modules/s3/variables.tf
variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
}

variable "environment" {
  description = "Entorno"
  type        = string
}

variable "tags" {
  description = "Tags comunes"
  type        = map(string)
  default     = {}
}

# modules/s3/main.tf
resource "aws_s3_bucket" "app_bucket" {
  bucket = "${var.project_name}-${var.environment}-bucket"
  tags   = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-bucket"
    Type = "storage"
  })
}

resource "aws_s3_bucket_versioning" "app_bucket" {
  bucket = aws_s3_bucket.app_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

# modules/s3/outputs.tf
output "bucket_name" {
  description = "Nombre del bucket S3"
  value       = aws_s3_bucket.app_bucket.bucket
}

output "bucket_arn" {
  description = "ARN del bucket S3"
  value       = aws_s3_bucket.app_bucket.arn
}
```

### 🎯 Ejercicio 2: Usar el Módulo S3
Modifica `main.tf` para incluir el módulo S3:

```hcl
module "s3" {
  source = "./modules/s3"

  project_name = var.project_name
  environment  = var.environment
  tags         = local.common_tags
}
```

### 🎯 Ejercicio 3: Variables Condicionales
Crea una variable que solo cree el bucket en producción:

```hcl
# variables.tf
variable "create_s3_bucket" {
  description = "Crear bucket S3"
  type        = bool
  default     = false
}

# main.tf
module "s3" {
  count  = var.create_s3_bucket ? 1 : 0
  source = "./modules/s3"
  
  project_name = var.project_name
  environment  = var.environment
  tags         = local.common_tags
}
```

### 🎯 Ejercicio 4: Data Sources
Usar un data source para obtener la región actual:

```hcl
data "aws_region" "current" {}

data "aws_caller_identity" "current" {}

output "account_info" {
  value = {
    account_id = data.aws_caller_identity.current.account_id
    region     = data.aws_region.current.name
  }
}
```

---

## 🚀 Próximos Pasos

### Para Continuar Aprendiendo:

1. **📖 Estudiar el Sprint 2**: Lambda, CloudWatch, API Gateway
2. **🔧 Practicar**: Crear módulos adicionales
3. **📚 Documentación**: [Terraform Registry](https://registry.terraform.io/)
4. **🧪 Experimentar**: Crear recursos de prueba
5. **🔒 Profundizar**: Remote state, workspaces, CI/CD

### Recursos Adicionales:
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws)
- [Terraform Best Practices](https://www.terraform-best-practices.com/)
- [HCL Syntax](https://www.terraform.io/language/syntax/configuration)

---

## 📝 Resumen de Conceptos Clave

| Concepto | Definición | Ejemplo del Proyecto |
|----------|------------|---------------------|
| **Provider** | Plugin para interactuar con APIs | `hashicorp/aws` |
| **Resource** | Componente de infraestructura | `aws_iam_role` |
| **Variable** | Parámetro de entrada | `var.project_name` |
| **Local** | Valor calculado | `local.common_tags` |
| **Output** | Valor de salida | `module.secrets.secret_arn` |
| **Module** | Contenedor reutilizable | `./modules/iam` |
| **State** | Estado de la infraestructura | `terraform.tfstate` |
| **Data Source** | Consultar recursos existentes | `data.aws_region.current` |

---

**🎓 ¡Felicitaciones! Ahora tienes una base sólida en Terraform basada en ejemplos reales.**

*Siguiente paso: Aplicar estos conceptos en el Sprint 2 del proyecto.*
