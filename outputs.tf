output "vpc_id" {
  description = "ID da VPC criada."
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "IDs das subnets públicas."
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs das subnets privadas."
  value       = module.vpc.private_subnet_ids
}

output "ecs_cluster_name" {
  description = "Nome do cluster ECS."
  value       = module.ecs.cluster_name
}

output "ecs_service_name" {
  description = "Nome do serviço ECS."
  value       = module.ecs.service_name
}

output "alb_dns_name" {
  description = "DNS do Application Load Balancer (vazio se enable_alb = false)."
  value       = module.ecs.alb_dns_name
}

output "artifacts_bucket_name" {
  description = "Nome do bucket S3 de artefatos."
  value       = module.s3.bucket_name
}

output "artifacts_bucket_arn" {
  description = "ARN do bucket S3 de artefatos."
  value       = module.s3.bucket_arn
  sensitive   = false
}
