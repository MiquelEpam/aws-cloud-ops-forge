output "alb_dns_name" {
  value       = aws_lb.this.dns_name
  description = "Internal ALB DNS name for Kibana/Elasticsearch listeners."
}

output "kibana_url" {
  value       = "http://${aws_lb.this.dns_name}:5601"
  description = "Kibana URL (internal)."
}

output "elasticsearch_url" {
  value       = "http://${aws_lb.this.dns_name}:9200"
  description = "Elasticsearch URL (internal)."
}

