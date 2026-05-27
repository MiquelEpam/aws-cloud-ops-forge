terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = ">= 2.0"
    }
  }
}

data "aws_region" "current" {}

resource "aws_ecs_cluster" "this" {
  name = "${var.name_prefix}-elk"
  tags = var.tags
}

resource "aws_cloudwatch_log_group" "ecs" {
  name              = "/ecs/${var.name_prefix}-elk"
  retention_in_days = 30
  tags              = var.tags
}

resource "aws_security_group" "alb" {
  name        = "${var.name_prefix}-elk-alb"
  description = "ALB access to Kibana/Elasticsearch"
  vpc_id      = var.vpc_id
  tags        = var.tags

  dynamic "ingress" {
    for_each = toset(var.allowed_ingress_cidrs)
    content {
      description = "Kibana"
      from_port   = 5601
      to_port     = 5601
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
    }
  }

  dynamic "ingress" {
    for_each = toset(var.allowed_ingress_cidrs)
    content {
      description = "Elasticsearch"
      from_port   = 9200
      to_port     = 9200
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "task" {
  name        = "${var.name_prefix}-elk-task"
  description = "ECS task security group"
  vpc_id      = var.vpc_id
  tags        = var.tags

  ingress {
    from_port       = 9200
    to_port         = 9200
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  ingress {
    from_port       = 5601
    to_port         = 5601
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_iam_role" "task_execution" {
  name = "${var.name_prefix}-elk-exec"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { Service = "ecs-tasks.amazonaws.com" }
        Action    = "sts:AssumeRole"
      }
    ]
  })
  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "task_execution" {
  role       = aws_iam_role.task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_lb" "this" {
  name               = substr("${var.name_prefix}-elk", 0, 32)
  internal           = true
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = var.subnet_ids
  tags               = var.tags
}

resource "aws_lb_target_group" "kibana" {
  name        = substr("${var.name_prefix}-kibana", 0, 32)
  port        = 5601
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"

  health_check {
    path = "/api/status"
  }
  tags = var.tags
}

resource "aws_lb_target_group" "es" {
  name        = substr("${var.name_prefix}-es", 0, 32)
  port        = 9200
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"

  health_check {
    path = "/"
  }
  tags = var.tags
}

resource "aws_lb_listener" "kibana" {
  load_balancer_arn = aws_lb.this.arn
  port              = 5601
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.kibana.arn
  }
}

resource "aws_lb_listener" "es" {
  load_balancer_arn = aws_lb.this.arn
  port              = 9200
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.es.arn
  }
}

locals {
  es_env = [
    { name = "discovery.type", value = "single-node" },
    { name = "xpack.security.enabled", value = "false" },
    { name = "xpack.security.enrollment.enabled", value = "false" },
    { name = "ES_JAVA_OPTS", value = "-Xms512m -Xmx512m" },
    { name = "network.host", value = "0.0.0.0" },
  ]
  kibana_env = [
    { name = "ELASTICSEARCH_HOSTS", value = "http://127.0.0.1:9200" },
    { name = "SERVER_HOST", value = "0.0.0.0" },
  ]
}

resource "aws_ecs_task_definition" "this" {
  family                   = "${var.name_prefix}-elk"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = tostring(var.cpu)
  memory                   = tostring(var.memory)
  execution_role_arn       = aws_iam_role.task_execution.arn

  container_definitions = jsonencode([
    {
      name      = "elasticsearch"
      image     = var.elasticsearch_image
      essential = true
      portMappings = [
        { containerPort = 9200, hostPort = 9200, protocol = "tcp" }
      ]
      environment = local.es_env
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.ecs.name
          awslogs-region        = data.aws_region.current.id
          awslogs-stream-prefix = "elasticsearch"
        }
      }
    },
    {
      name      = "kibana"
      image     = var.kibana_image
      essential = true
      dependsOn = [{ containerName = "elasticsearch", condition = "START" }]
      portMappings = [
        { containerPort = 5601, hostPort = 5601, protocol = "tcp" }
      ]
      environment = local.kibana_env
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.ecs.name
          awslogs-region        = data.aws_region.current.id
          awslogs-stream-prefix = "kibana"
        }
      }
    }
  ])

  tags = var.tags
}

resource "aws_ecs_service" "this" {
  name            = "${var.name_prefix}-elk"
  cluster         = aws_ecs_cluster.this.id
  task_definition = aws_ecs_task_definition.this.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = var.subnet_ids
    security_groups  = [aws_security_group.task.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.es.arn
    container_name   = "elasticsearch"
    container_port   = 9200
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.kibana.arn
    container_name   = "kibana"
    container_port   = 5601
  }

  depends_on = [
    aws_lb_listener.es,
    aws_lb_listener.kibana
  ]

  tags = var.tags
}

resource "aws_iam_role" "ingest" {
  count = var.create_log_ingest_lambda ? 1 : 0

  name = "${var.name_prefix}-elk-ingest"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { Service = "lambda.amazonaws.com" }
        Action    = "sts:AssumeRole"
      }
    ]
  })
  tags = var.tags
}

resource "aws_iam_role_policy" "ingest" {
  count = var.create_log_ingest_lambda ? 1 : 0

  name = "${var.name_prefix}-elk-ingest"
  role = aws_iam_role.ingest[0].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "*"
      }
    ]
  })
}

data "archive_file" "ingest_zip" {
  count = var.create_log_ingest_lambda ? 1 : 0

  type        = "zip"
  source_dir  = "${path.module}/ingest_lambda"
  output_path = "${path.module}/.build/elk-ingest.zip"
}

resource "aws_lambda_function" "ingest" {
  count = var.create_log_ingest_lambda ? 1 : 0

  function_name = "${var.name_prefix}-elk-ingest"
  role          = aws_iam_role.ingest[0].arn
  handler       = "handler.handler"
  runtime       = "python3.12"

  filename         = data.archive_file.ingest_zip[0].output_path
  source_code_hash = data.archive_file.ingest_zip[0].output_base64sha256

  environment {
    variables = {
      ELASTICSEARCH_URL = "http://${aws_lb.this.dns_name}:9200"
      INDEX_NAME        = "${var.name_prefix}-logs"
    }
  }

  tags = var.tags
}

resource "aws_cloudwatch_log_group" "ingest" {
  count = var.create_log_ingest_lambda ? 1 : 0

  name              = "/aws/lambda/${aws_lambda_function.ingest[0].function_name}"
  retention_in_days = var.lambda_log_retention_days
  tags              = var.tags
}

resource "aws_lambda_permission" "allow_logs" {
  count = var.create_log_ingest_lambda ? 1 : 0

  statement_id  = "AllowExecutionFromCloudWatchLogs"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.ingest[0].function_name
  principal     = "logs.${data.aws_region.current.id}.amazonaws.com"
  source_arn    = "arn:aws:logs:${data.aws_region.current.id}:*:log-group:${var.source_log_group_name}:*"
}

resource "aws_cloudwatch_log_subscription_filter" "to_ingest" {
  count = var.create_log_ingest_lambda ? 1 : 0

  name            = "${var.name_prefix}-elk-ingest"
  log_group_name  = var.source_log_group_name
  filter_pattern  = ""
  destination_arn = aws_lambda_function.ingest[0].arn

  depends_on = [aws_lambda_permission.allow_logs]
}

