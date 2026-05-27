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
data "aws_caller_identity" "current" {}

resource "aws_sns_topic" "alerts" {
  name = "${var.name_prefix}-${var.alarm_sns_topic_name_suffix}"
  tags = var.tags
}

data "aws_ssm_parameter" "opsgenie_api_key" {
  name            = var.opsgenie_api_key_ssm_param_name
  with_decryption = true
}

resource "aws_iam_role" "forwarder" {
  name = "${var.name_prefix}-opsgenie-forwarder"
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

resource "aws_iam_role_policy" "forwarder" {
  name = "${var.name_prefix}-opsgenie-forwarder"
  role = aws_iam_role.forwarder.id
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

data "archive_file" "forwarder_zip" {
  type        = "zip"
  source_dir  = "${path.module}/../../../../apps/opsgenie-forwarder/src"
  output_path = "${path.module}/.build/opsgenie-forwarder.zip"
}

resource "aws_lambda_function" "forwarder" {
  function_name = "${var.name_prefix}-opsgenie-forwarder"
  role          = aws_iam_role.forwarder.arn
  handler       = "handler.handler"
  runtime       = "python3.12"

  filename         = data.archive_file.forwarder_zip.output_path
  source_code_hash = data.archive_file.forwarder_zip.output_base64sha256

  environment {
    variables = {
      OPSGENIE_API_KEY  = data.aws_ssm_parameter.opsgenie_api_key.value
      OPSGENIE_REGION   = var.opsgenie_region
      OPSGENIE_TEAM     = var.opsgenie_team
      OPSGENIE_PRIORITY = var.opsgenie_priority
    }
  }

  tags = var.tags
}

resource "aws_cloudwatch_log_group" "forwarder" {
  name              = "/aws/lambda/${aws_lambda_function.forwarder.function_name}"
  retention_in_days = var.lambda_log_retention_days
  tags              = var.tags
}

resource "aws_sns_topic_subscription" "forwarder" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "lambda"
  endpoint  = aws_lambda_function.forwarder.arn
}

resource "aws_lambda_permission" "allow_sns" {
  statement_id  = "AllowExecutionFromSNS"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.forwarder.function_name
  principal     = "sns.amazonaws.com"
  source_arn    = aws_sns_topic.alerts.arn
}

