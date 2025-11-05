# Plan de Infraestructura Terraform - Chatbot WhatsApp AWS

## Información del Proyecto

- **Proyecto**: Chatbot Inteligente WhatsApp con AWS y Twilio
- **Metodología**: Specification-Driven Development (SDD)
- **Herramienta IaC**: Terraform
- **Fecha de Creación**: 2025-07-19
- **Versión**: 1.0
- **Basado en**: Guía de Implementación Chatbot WhatsApp (Obsidian)

---

## 1. Resumen

Este plan define la implementación de infraestructura como código (IaC) utilizando Terraform para automatizar el despliegue del chatbot de WhatsApp descrito en la guía de implementación. La infraestructura incluye todos los componentes de AWS necesarios para el funcionamiento del bot: Lambda, API Gateway, Secrets Manager, IAM y CloudWatch.

### Objetivos del Plan

- ✅ **Automatización Completa**: Despliegue automatizado de toda la infraestructura AWS
- ✅ **Reproducibilidad**: Capacidad de recrear el entorno en múltiples cuentas/regiones
- ✅ **Seguridad**: Implementación de mejores prácticas de seguridad desde el código
- ✅ **Escalabilidad**: Arquitectura preparada para crecimiento futuro
- ✅ **Mantenibilidad**: Código modular y bien documentado

---

## 2. Arquitectura de Infraestructura

### Componentes AWS a Implementar

```mermaid
graph TB
    subgraph "Terraform Modules"
        TF_IAM[📋 IAM Module]
        TF_SECRETS[🔐 Secrets Module]
        TF_LAMBDA[⚙️ Lambda Module]
        TF_API[🚪 API Gateway Module]
        TF_LOGS[📊 CloudWatch Module]
    end

    subgraph "AWS Resources"
        IAM_ROLE[IAM Role & Policies]
        SECRETS[Secrets Manager]
        LAMBDA[Lambda Function]
        API_GW[API Gateway HTTP]
        CW_LOGS[CloudWatch Log Groups]
    end

    TF_IAM --> IAM_ROLE
    TF_SECRETS --> SECRETS
    TF_LAMBDA --> LAMBDA
    TF_API --> API_GW
    TF_LOGS --> CW_LOGS

    IAM_ROLE -.-> LAMBDA
    SECRETS -.-> LAMBDA
    API_GW --> LAMBDA
    LAMBDA --> CW_LOGS
```

---

## 3. Especificaciones Técnicas Detalladas

### 3.1 Estructura del Proyecto Terraform

```
terraform/
├── main.tf                 # Configuración principal
├── variables.tf            # Variables de entrada
├── outputs.tf             # Outputs del proyecto
├── terraform.tfvars       # Valores de variables
├── versions.tf            # Versiones de providers
└── modules/
    ├── iam/
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── secrets/
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── lambda/
    │   ├── main.tf
    │   ├── variables.tf
    │   ├── outputs.tf
    │   └── lambda_function.py
    ├── api_gateway/
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    └── cloudwatch/
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

### 3.2 Especificaciones por Módulo

#### 🔐 Módulo: Secrets Manager

**Propósito**: Almacenar de forma segura las credenciales de Twilio

**Especificaciones**:
- **Recurso Principal**: `aws_secretsmanager_secret`
- **Nombre del Secreto**: `chatbot/twilio_credentials`
- **Tipo**: Secreto genérico (key-value pairs)
- **Claves Requeridas**:
  - `TWILIO_ACCOUNT_SID`
  - `TWILIO_AUTH_TOKEN`
- **Rotación**: Habilitada (opcional)
- **KMS**: Usar clave por defecto de AWS
- **Tags**: Incluir environment, project, terraform

**Entradas**:
```hcl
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
```

**Salidas**:
```hcl
output "secret_arn" {
  description = "ARN del secreto de Twilio"
  value       = aws_secretsmanager_secret.twilio_credentials.arn
}
```

#### 📋 Módulo: IAM

**Propósito**: Crear rol de ejecución y políticas para Lambda

**Especificaciones**:
- **Rol Principal**: `ChatbotLambdaRole`
- **Trusted Entity**: `lambda.amazonaws.com`
- **Políticas Administradas**:
  - `arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole`
- **Política Personalizada**: Acceso a Secrets Manager
- **Principio de Menor Privilegio**: Solo permisos necesarios

**Recursos**:
1. `aws_iam_role` - Rol principal de Lambda
2. `aws_iam_role_policy_attachment` - Política básica de Lambda
3. `aws_iam_role_policy` - Política personalizada para Secrets Manager

**Política Personalizada** (JSON):
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "secretsmanager:GetSecretValue"
      ],
      "Resource": "${secret_arn}"
    }
  ]
}
```

#### ⚙️ Módulo: Lambda

**Propósito**: Función Lambda con lógica del chatbot

**Especificaciones**:
- **Nombre**: `whatsapp-bot-handler`
- **Runtime**: `python3.11`
- **Handler**: `lambda_function.lambda_handler`
- **Timeout**: 30 segundos
- **Memory**: 128 MB (inicial)
- **Arquitectura**: `x86_64`
- **Código**: Empaquetado desde archivo local
- **Variables de Entorno**:
  - `SECRET_NAME`: ARN del secreto de Twilio

**Dependencias**:
- `twilio` library
- `boto3` (incluido por defecto)

**Trigger**: API Gateway (configurado en módulo API Gateway)

#### 🚪 Módulo: API Gateway

**Propósito**: HTTP API para recibir webhooks de Twilio

**Especificaciones**:
- **Tipo**: HTTP API (no REST API)
- **Protocolo**: HTTPS
- **Método**: POST
- **Ruta**: `/webhook`
- **Integración**: Lambda Proxy Integration
- **CORS**: Deshabilitado (no necesario para webhooks)
- **Throttling**: Configurar límites apropiados
- **Logging**: Habilitado

**Recursos**:
1. `aws_apigatewayv2_api` - HTTP API principal
2. `aws_apigatewayv2_integration` - Integración con Lambda
3. `aws_apigatewayv2_route` - Ruta POST /webhook
4. `aws_apigatewayv2_stage` - Stage de deployment
5. `aws_lambda_permission` - Permiso para API Gateway invocar Lambda

#### 📊 Módulo: CloudWatch

**Propósito**: Logging y monitoreo

**Especificaciones**:
- **Log Group**: `/aws/lambda/whatsapp-bot-handler`
- **Retention**: 14 días (configurable)
- **Métricas**: Usar métricas por defecto de Lambda
- **Alarms**: Configurar para errores y timeouts

---

## 4. Variables de Configuración

### 4.1 Variables Principales

```hcl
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
```

### 4.2 Tags Estándar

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

---

## 5. Salidas del Proyecto

```hcl
# outputs.tf

output "api_gateway_url" {
  description = "URL del webhook de API Gateway"
  value       = module.api_gateway.webhook_url
}

output "lambda_function_name" {
  description = "Nombre de la función Lambda"
  value       = module.lambda.function_name
}

output "lambda_function_arn" {
  description = "ARN de la función Lambda"
  value       = module.lambda.function_arn
}

output "secret_name" {
  description = "Nombre del secreto en Secrets Manager"
  value       = module.secrets.secret_name
  sensitive   = true
}

output "cloudwatch_log_group" {
  description = "Nombre del grupo de logs de CloudWatch"
  value       = module.cloudwatch.log_group_name
}
```

---

## 6. Plan de Implementación

### Fase 1: Configuración Inicial (Sprint 1)
- [ ] **Setup del proyecto Terraform**
  - Crear estructura de directorios
  - Configurar providers y versiones
  - Setup de remote state (S3 + DynamoDB)

### Fase 2: Módulos Base (Sprint 1-2)
- [ ] **Módulo IAM**
  - Crear rol de Lambda
  - Políticas de seguridad
  - Testing con terraform plan
- [ ] **Módulo Secrets Manager**
  - Crear secreto para credenciales
  - Configurar KMS encryption
  - Testing de acceso

### Fase 3: Módulos de Aplicación (Sprint 2)
- [ ] **Módulo Lambda**
  - Empaquetado de código Python
  - Configuración de runtime
  - Variables de entorno
- [ ] **Módulo CloudWatch**
  - Log groups
  - Métricas básicas

### Fase 4: Exposición de API (Sprint 2-3)
- [ ] **Módulo API Gateway**
  - HTTP API setup
  - Integración con Lambda
  - Configuración de rutas

### Fase 5: Testing e Integración (Sprint 3)
- [ ] **Testing de Infraestructura**
  - Terraform validate
  - Terraform plan
  - Deployment en entorno dev
- [ ] **Pruebas de Conectividad**
  - Test del endpoint
  - Integración con Twilio
  - Verificación de logs

---

## 7. Consideraciones de Seguridad

### 7.1 Mejores Prácticas Implementadas

- ✅ **Secrets Management**: Credenciales en AWS Secrets Manager
- ✅ **IAM Least Privilege**: Permisos mínimos necesarios
- ✅ **Encryption**: KMS encryption para secretos
- ✅ **Network Security**: Lambda en VPC (opcional)
- ✅ **API Security**: HTTPS only, sin CORS innecesario

### 7.2 Controles de Seguridad

```hcl
# Ejemplo de política restrictiva
resource "aws_iam_role_policy" "secrets_access" {
  name = "secrets-manager-access"
  role = aws_iam_role.lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue"
        ]
        Resource = aws_secretsmanager_secret.twilio_credentials.arn
        Condition = {
          StringEquals = {
            "secretsmanager:ResourceTag/Project" = var.project_name
          }
        }
      }
    ]
  })
}
```

---

## 8. Estrategia de Testing

### 8.1 Niveles de Testing

1. **Unit Testing**: Validación de módulos individuales
2. **Integration Testing**: Pruebas entre módulos
3. **End-to-End Testing**: Flujo completo con Twilio

### 8.2 Herramientas de Testing

- **terratest**: Testing automatizado de infraestructura
- **terraform validate**: Validación de sintaxis
- **terraform plan**: Revisión de cambios
- **checkov**: Análisis de seguridad estático

---

## 9. Plan de Evolución Futura

### 9.1 Mejoras Planificadas (Fase 5 de la Guía)

- [ ] **Integración con Amazon Lex**
  - Módulo Lex para NLU
  - Políticas IAM adicionales
- [ ] **Integración con Amazon Bedrock**
  - Módulo Bedrock para AI
  - Knowledge Base setup
- [ ] **Orquestación con Step Functions**
  - Módulo Step Functions
  - Estados y transiciones

### 9.2 Mejoras de Infraestructura

- [ ] **Multi-Environment Support**
  - Workspaces de Terraform
  - Configuraciones por entorno
- [ ] **Monitoring Avanzado**
  - CloudWatch Dashboards
  - Alarmas personalizadas
- [ ] **CI/CD Integration**
  - GitHub Actions
  - Automated testing

---

## 10. Criterios de Aceptación

### 10.1 Funcionales

- ✅ La infraestructura se despliega sin errores
- ✅ El endpoint de API Gateway es accesible
- ✅ Lambda procesa webhooks de Twilio correctamente
- ✅ Los logs aparecen en CloudWatch
- ✅ Las credenciales se leen desde Secrets Manager

### 10.2 No Funcionales

- ✅ Tiempo de despliegue < 5 minutos
- ✅ Código Terraform pasa validaciones de seguridad
- ✅ Documentación completa y actualizada
- ✅ Configuración reproducible en múltiples entornos

---

## 11. Próximos Pasos

1. **Crear estructura de proyecto Terraform**
2. **Implementar módulo por módulo siguiendo SDD**
3. **Configurar CI/CD pipeline**
4. **Documentar proceso de deployment**
5. **Entrenar equipo en mantenimiento**

---

**Documento creado bajo metodología Specification-Driven Development (SDD)**  
*Este plan sirve como especificación técnica para la implementación de infraestructura usando Terraform*
