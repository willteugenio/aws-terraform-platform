data "aws_iam_policy_document" "ecs_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

# Execution role: o ECS usa para puxar a imagem e escrever logs.
# Least privilege: só ECR (GetAuthorizationToken + pull) e CloudWatch Logs.
resource "aws_iam_role" "execution" {
  name               = "${var.name}-ecs-execution"
  assume_role_policy = data.aws_iam_policy_document.ecs_assume_role.json
}

resource "aws_iam_role_policy_attachment" "execution" {
  role       = aws_iam_role.execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# Task role: permissões da aplicação em runtime.
# Least privilege: só leitura no bucket de artefatos deste projeto,
# e nada mais. Nenhum acesso a outros buckets, nenhuma escrita.
resource "aws_iam_role" "task" {
  name               = "${var.name}-ecs-task"
  assume_role_policy = data.aws_iam_policy_document.ecs_assume_role.json
}

resource "aws_iam_policy" "task_s3_read" {
  name        = "${var.name}-task-s3-read"
  description = "Leitura apenas no bucket de artefatos do projeto."

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ListBucket"
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = [var.artifacts_bucket_arn]
      },
      {
        Sid      = "GetObject"
        Effect   = "Allow"
        Action   = ["s3:GetObject"]
        Resource = ["${var.artifacts_bucket_arn}/*"]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "task_s3_read" {
  role       = aws_iam_role.task.name
  policy_arn = aws_iam_policy.task_s3_read.arn
}
