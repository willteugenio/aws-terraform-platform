variable "project_name" {
  description = "Prefixo usado em nomes e tags de todos os recursos."
  type        = string
  default     = "willian-platform"
}

variable "environment" {
  description = "Ambiente (dev, staging, prod). Controla tags e defaults de escala."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment deve ser dev, staging ou prod."
  }
}

variable "aws_region" {
  description = "Região AWS. sa-east-1 (São Paulo) é o padrão por proximidade."
  type        = string
  default     = "sa-east-1"
}

variable "vpc_cidr" {
  description = "CIDR da VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "az_count" {
  description = "Número de Availability Zones a usar (2 por padrão, para alta disponibilidade)."
  type        = number
  default     = 2
}

variable "enable_nat_gateway" {
  description = "Cria NAT Gateway para as subnets privadas (custo mensal). Em dev, deixar false e usar apenas subnets públicas para o exemplo."
  type        = bool
  default     = false
}

variable "container_image" {
  description = "Imagem do container de exemplo servido pelo ECS."
  type        = string
  default     = "public.ecr.aws/nginx/nginx:latest"
}

variable "container_port" {
  description = "Porta exposta pelo container."
  type        = number
  default     = 80
}

variable "desired_count" {
  description = "Número de tarefas ECS desejadas."
  type        = number
  default     = 1
}

variable "enable_alb" {
  description = "Cria Application Load Balancer na frente do ECS (custo mensal)."
  type        = bool
  default     = true
}
