# Plataforma AWS com Terraform — VPC, ECS Fargate, S3 e IAM least-privilege

Infraestrutura como Código na AWS com Terraform, organizada em
módulos. É a stack que usei no dia a dia como Analista OpsTech na
Equals (AWS, Oracle Cloud, Terraform, Ansible, Jenkins, Grafana,
Zabbix) — aqui aplicada a uma plataforma mínima, mas completa e
reprodutível: rede, computação, armazenamento e IAM.

> **Nada aqui foi aplicado em conta real.** Não há credenciais,
> secrets ou dados reais neste repositório. O `apply` só roda com
> credenciais AWS configuradas localmente.

## Arquitetura

```
Internet
   |
   v
Application Load Balancer (subnets públicas, 2 AZs)
   |
   v
ECS Fargate — container nginx de exemplo (subnets públicas, 2 AZs)
   |  logs -> CloudWatch Logs (/ecs/willian-platform-dev, 14 dias)
   |  leitura -> S3 (bucket de artefatos)
   |
VPC 10.0.0.0/16
  ├── Subnets públicas  (2 AZs, com Internet Gateway)
  └── Subnets privadas (2 AZs, sem saída por padrão; NAT opcional)
IAM least-privilege
  ├── Execution role: só ECR pull + CloudWatch Logs
  └── Task role: só s3:GetObject / s3:ListBucket no bucket do projeto
S3
  └── Bucket de artefatos: versionamento, criptografia AES256,
      bloqueio de acesso público e lifecycle (90 dias)
```

Por que ECS Fargate e não EKS aqui: para uma plataforma de exemplo,
o Fargate entrega o mesmo padrão — VPC, ALB, IAM, logs e IaC — com
custo e complexidade menores. EKS seria o próximo passo para cargas
com orquestração de Kubernetes (tenho certificado Alura em
Kubernetes).

## Decisões

- **Módulos separados** (`vpc`, `iam`, `s3`, `ecs`): cada módulo tem
  `main.tf`, `variables.tf` e `outputs.tf`, e o root só compõe.
- **2 AZs por padrão:** alta disponibilidade desde o início, mesmo
  em dev.
- **NAT Gateway desligado por padrão** (`enable_nat_gateway = false`):
  é o recurso mais caro deste projeto. As subnets privadas ficam
  prontas; ligue só quando precisar de saída para a internet a
  partir delas.
- **Security groups restritivos:** o ALB aceita HTTP da internet; o
  ECS só aceita tráfego vindo do ALB, na porta do container.
- **S3 seguro por padrão:** versionamento, criptografia, bloqueio de
  acesso público e lifecycle. A task role só lê este bucket.
- **Backend local por padrão:** o `versions.tf` traz, comentado, o
  backend S3 + DynamoDB para uso em equipe. Nunca commite
  `terraform.tfstate` — está no `.gitignore`.
- **Região padrão `sa-east-1`** (São Paulo), por proximidade.

## Custo estimado

Estimativa aproximada em `sa-east-1`, com os defaults (`dev`, 1 tarefa
Fargate 0.25 vCPU / 0.5 GB, ALB ligado, sem NAT):

| Recurso | Custo aproximado / mês |
| --- | --- |
| ECS Fargate (1 tarefa) | ~US$ 13 |
| Application Load Balancer | ~US$ 16 + tráfego |
| S3 + CloudWatch Logs | < US$ 1 |
| VPC, subnets, security groups | US$ 0 |
| **Total aproximado** | **~US$ 30 / mês** |

Com `enable_alb = false` e sem NAT, o custo cai para quase só o
Fargate. Com NAT Gateway ligado, some ~US$ 32 / mês por NAT.
**Sempre rode `terraform destroy` ao terminar o teste e confira o
custo no Cost Explorer.** Valores são estimativas e variam com uso e
com a tabela de preços da AWS.

## Como rodar

```bash
cd aws-terraform-platform
cp terraform.tfvars.example terraform.tfvars
# Ajuste terraform.tfvars se quiser (região, ambiente, etc.)

terraform fmt -recursive
terraform init
terraform validate
terraform plan
terraform apply
```

Ver os outputs:

```bash
terraform output alb_dns_name
curl http://$(terraform output -raw alb_dns_name)
```

Destruir tudo ao terminar:

```bash
terraform destroy
```

## CI

O workflow `.github/workflows/terraform.yml` roda em todo push e PR:
`terraform fmt -check`, `terraform init -backend=false` e
`terraform validate`. O `plan` real está comentado porque precisa de
credenciais AWS como secrets do repositório.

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
    ├── s3/    # bucket de artefatos, seguro por padrão
    └── ecs/   # cluster, task definition, service, ALB, logs
```
