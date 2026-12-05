variable "name" {
  description = "Prefixo de nomes e tags."
  type        = string
}

variable "artifacts_bucket_arn" {
  description = "ARN do bucket S3 que a task pode ler."
  type        = string
}
