output "alb_dns" {
  value       = aws_lb.alb.dns_name
  description = "DNS del Load Balancer - usa esto para acceder a la API"
}

output "rabbitmq_public_ip" {
  value       = aws_instance.rabbitmq.public_ip
  description = "IP publica de RabbitMQ"
}

output "postgres_public_ip" {
  value       = aws_instance.postgres.public_ip
  description = "IP publica de PostgreSQL"
}

output "api_1_public_ip" {
  value       = aws_instance.api[0].public_ip
  description = "IP publica de API Server 1"
}

output "api_2_public_ip" {
  value       = aws_instance.api[1].public_ip
  description = "IP publica de API Server 2"
}
