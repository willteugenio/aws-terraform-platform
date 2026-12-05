# Plataforma AWS com Terraform

[![Terraform](https://github.com/willteugenio/aws-terraform-platform/actions/workflows/terraform.yml/badge.svg)](https://github.com/willteugenio/aws-terraform-platform/actions/workflows/terraform.yml)

Subo uma plataforma na AWS com Terraform, sem clicar no console. Montei este projeto para praticar o que eu usava como Analista OpsTech na Equals: VPC, ECS, S3 e IAM, tudo versionado e reprodutível.

O projeto cria uma VPC 10.0.0.0/16 com subnets públicas e privadas em 2 AZs, um cluster ECS Fargate com um container nginx de exemplo atrás de um Application Load Balancer, um bucket S3 para artefatos e duas roles IAM com o mínimo de permissão necessário. Os logs vão para o CloudWatch, com retenção de 14 dias.

Licença MIT. Ver LICENSE.

## Arquitetura

```
Internet
   |
   v
Application Load Balancer (subnets públicas, 2 AZs)
   |
   v
ECS Fargate, container nginx (subnets públicas, 2 AZs)
   |  logs: CloudWatch Logs (/ecs/willian-platform-dev, 14 dias)
   |  leitura: S3 (bucket de artefatos)
   |
VPC 10.0.0.0/16
  ├── Subnets públicas (2 AZs, com Internet Gateway)
  └── Subnets privadas (2 AZs, sem saída por padrão; NAT opcional)
IAM
  ├── Execution role: ECR pull e CloudWatch Logs
  └── Task role: s3:GetObject e s3:ListBucket no bucket do projeto
S3
  └── Bucket de artefatos: versionamento, AES256, bloqueio de acesso público, lifecycle de 90 dias
```

## Decisões

Fargate, não EKS. Para uma plataforma de exemplo, o Fargate cobre o que eu queria praticar (VPC, ALB, IAM, logs, IaC) com menos custo e menos peças móveis. EKS faria sentido com mais serviços e necessidade de Kubernetes de verdade. Tenho certificado Alura em Kubernetes, mas aqui ele seria exagero.

NAT Gateway desligado por padrão (`enable_nat_gateway = false`). É o recurso mais caro do projeto, cerca de US$ 32 por mês. As subnets privadas já existem. Ligo o NAT só quando precisar de saída para a internet a partir delas.

Backend local por padrão. O `versions.tf` traz, comentado, um backend S3 com lock em DynamoDB para uso em equipe. Num projeto solo, o state local basta. O `.gitignore` já bloqueia `terraform.tfstate` e `terraform.tfvars`.

ALB em HTTP, sem HTTPS. O exemplo serve um container nginx sem certificado. Em produção eu colocaria um certificado ACM e um listener HTTPS.

## Custo estimado

Estimativa em `sa-east-1`, com os defaults (dev, 1 tarefa Fargate 0.25 vCPU / 0.5 GB, ALB ligado, sem NAT):

| Recurso | Custo aproximado por mês |
| --- | --- |
| ECS Fargate (1 tarefa) | ~US$ 13 |
| Application Load Balancer | ~US$ 16 + tráfego |
| S3 + CloudWatch Logs | < US$ 1 |
| VPC, subnets, security groups | US$ 0 |
| Total aproximado | ~US$ 30 / mês |

Com `enable_alb = false` e sem NAT, sobra quase só o Fargate. Com NAT ligado, some ~US$ 32 por mês por NAT. São estimativas da tabela de preços da AWS e variam com o uso. Rode `terraform destroy` ao terminar o teste e confira no Cost Explorer.

## Como rodar

```bash
cd aws-terraform-platform
cp terraform.tfvars.example terraform.tfvars
terraform fmt -recursive
terraform init
terraform validate
terraform plan
terraform apply
```

Depois do apply:

```bash
terraform output alb_dns_name
curl http://$(terraform output -raw alb_dns_name)
```

O curl deve responder com a página padrão do nginx. Para destruir tudo:

```bash
terraform destroy
```

## Como eu verifiquei

Rodei com Terraform 1.9.8, sem credenciais AWS e sem aplicar nada:

```text
$ terraform fmt -check -recursive
(sem saída: formatação ok)
$ terraform validate
Success! The configuration is valid.
```

Não rodei `plan` nem `apply` aqui, porque não tenho conta AWS para isso neste ambiente. O workflow de CI roda `fmt -check`, `init -backend=false` e `validate` em todo push e PR. O `plan` está comentado no workflow porque precisa de credenciais AWS como secrets.

## Limitações

- Nunca apliquei este projeto em conta real. Não tenho saída de `plan` nem de `apply` para mostrar.
- O container é só um nginx de exemplo. Não há aplicação própria, autoscaling nem HTTPS.
- O state fica local por padrão. Não use assim em equipe.

## Próximos passos

- Aplicar em uma conta de testes e registrar a saída do `plan` aqui.
- Trocar o nginx por uma aplicação própria, com health check de verdade.
- Adicionar listener HTTPS com certificado ACM.

## Estrutura

```
.
├── main.tf                  # provider, locals, composição dos módulos
├── variables.tf             # entradas do projeto
├── outputs.tf               # VPC, subnets, ECS, ALB, S3
├── versions.tf              # Terraform >= 1.5, provider AWS ~> 5.0
├── terraform.tfvars.example # exemplo (nunca commite o .tfvars real)
└── modules/
    ├── vpc/   # VPC, subnets públicas/privadas, IGW, NAT opcional
    ├── iam/   # execution role e task role (least privilege)
    ├── s3/    # bucket de artefatos
    └── ecs/   # cluster, task definition, service, ALB, logs
```
