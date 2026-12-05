terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Backend local por padrão (projeto de portfólio).
  # Para uso em equipe, trocar por um backend S3 com DynamoDB lock:
  # backend "s3" {
  #   bucket         = "willian-platform-tfstate"
  #   key            = "platform/terraform.tfstate"
  #   region         = "sa-east-1"
  #   dynamodb_table = "willian-platform-tf-lock"
  #   encrypt        = true
  # }
}
