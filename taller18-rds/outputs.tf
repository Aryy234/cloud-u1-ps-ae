output "rds_endpoint_escritura" {
  description = "Endpoint de escritura (instancia primaria) del cluster"
  value       = aws_rds_cluster.mi-cluster.endpoint
}

output "rds_endpoint_lectura" {
  description = "Endpoint de solo lectura (instancias standby legibles)"
  value       = aws_rds_cluster.mi-cluster.reader_endpoint
}

output "rds_puerto" {
  description = "Puerto de PostgreSQL"
  value       = aws_rds_cluster.mi-cluster.port
}

output "subnets_usadas" {
  description = "Subnet usada en cada zona de disponibilidad"
  value       = { for az, s in data.aws_subnet.por_zona : az => s.id }
}

output "security_group_rds_id" {
  description = "ID del Security Group del cluster"
  value       = aws_security_group.mi-sg-rds.id
}
