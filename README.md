# WhatsApp Chatbot AWS - Terraform Infrastructure

Este proyecto implementa la infraestructura para un chatbot de WhatsApp usando AWS y Terraform, siguiendo la metodología Specification-Driven Development (SDD).

## 🚀 Sprint 1 - Componentes Implementados

- ✅ **Configuración base de Terraform**
- ✅ **Módulo IAM**: Rol y políticas para Lambda
- ✅ **Módulo Secrets Manager**: Almacenamiento seguro de credenciales Twilio

## 📁 Estructura del Proyecto

```
terraform/
├── main.tf                 # Configuración principal
├── variables.tf            # Variables de entrada
├── outputs.tf             # Outputs del proyecto
├── versions.tf            # Versiones de providers
├── terraform.tfvars.example # Ejemplo de variables
└── modules/
    ├── iam/               # ✅ Roles y políticas IAM
    ├── secrets/           # ✅ Secrets Manager
    ├── lambda/            # 🚧 Pendiente Sprint 2
    ├── api_gateway/       # 🚧 Pendiente Sprint 2
    └── cloudwatch/        # 🚧 Pendiente Sprint 2
```

## 🛠️ Configuración Inicial

### 1. Configurar credenciales AWS
```bash
aws configure
```

### 2. Copiar archivo de variables
```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
```

### 3. Editar terraform.tfvars con tus valores
```hcl
# Configuración del proyecto
project_name = "whatsapp-chatbot"
environment  = "dev"
aws_region   = "us-east-1"

# Credenciales de Twilio
twilio_account_sid = "YOUR_TWILIO_ACCOUNT_SID"
twilio_auth_token  = "YOUR_TWILIO_AUTH_TOKEN"
```

## 🚀 Deployment

### Inicializar Terraform
```bash
cd terraform
terraform init
```

### Validar configuración
```bash
terraform validate
```

### Revisar plan
```bash
terraform plan
```

### Aplicar cambios
```bash
terraform apply
```

## 🔒 Seguridad

- ✅ Credenciales almacenadas en AWS Secrets Manager
- ✅ Políticas IAM con principio de menor privilegio
- ✅ Encriptación KMS para secretos
- ✅ Tags de seguridad y trazabilidad

## 📋 Sprint 1 - Criterios de Aceptación

- [x] Estructura de proyecto Terraform creada
- [x] Módulo IAM implementado y testeado
- [x] Módulo Secrets Manager implementado y testeado
- [x] Configuración base funcional
- [x] Testing con `terraform validate` exitoso
- [x] Terraform init exitoso
- [ ] Testing con `terraform plan` exitoso (requiere credenciales AWS)
- [ ] Deployment en entorno dev (requiere credenciales AWS)

## 🔄 Próximos Sprints

### Sprint 2
- [ ] Módulo Lambda
- [ ] Módulo CloudWatch
- [ ] Módulo API Gateway

### Sprint 3
- [ ] Testing e integración
- [ ] Documentación completa
- [ ] CI/CD pipeline

## 📚 Documentación

- [Plan de Infraestructura Terraform](./terraform-infrastructure-plan.md)
- [Guía de Implementación Original](link-to-obsidian-guide)

---
**Proyecto desarrollado bajo metodología SDD (Specification-Driven Development)**
