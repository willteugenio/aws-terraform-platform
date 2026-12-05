variable "name" {
  description = "Prefixo de nomes e tags."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR da VPC."
  type        = string
}

variable "az_count" {
  description = "Número de Availability Zones."
  type        = number
  default     = 2
}

variable "enable_nat_gateway" {
  description = "Cria NAT Gateway (custo mensal). False por padrão em dev."
  type        = bool
  default     = false
}
