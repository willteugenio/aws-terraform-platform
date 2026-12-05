variable "name" {
  description = "Prefixo de nomes e tags."
  type        = string
}

variable "vpc_id" {
  description = "ID da VPC."
  type        = string
}

variable "public_subnet_ids" {
  description = "IDs das subnets públicas onde rodam ALB e ECS."
  type        = list(string)
}

variable "container_image" {
  description = "Imagem do container de exemplo."
  type        = string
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
  description = "Cria Application Load Balancer."
  type        = bool
  default     = true
}

variable "execution_role_arn" {
  description = "ARN da execution role do ECS."
  type        = string
}

variable "task_role_arn" {
  description = "ARN da task role do ECS."
  type        = string
}
