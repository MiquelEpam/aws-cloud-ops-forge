output "sns_topic_arn" {
  value       = aws_sns_topic.alerts.arn
  description = "SNS topic ARN for alarm notifications."
}

output "forwarder_lambda_name" {
  value       = aws_lambda_function.forwarder.function_name
  description = "Lambda function name used to forward alerts to Opsgenie."
}

