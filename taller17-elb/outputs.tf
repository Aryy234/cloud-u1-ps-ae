output "ids_instancias" {
  description = "IDs de las instancias EC2 creadas"
  value       = aws_instance.mi_instancia_elb[*].id
}

output "cantidad_instancias" {
  description = "Cantidad de instancias EC2 creadas"
  value       = length(aws_instance.mi_instancia_elb)
}

output "ip_publica_instancias" {
  description = "Direcciones IP públicas de las instancias EC2 creadas"
  value       = aws_instance.mi_instancia_elb[*].public_ip
}

output "ip_privada_instancias" {
  description = "Direcciones IP privadas de las instancias EC2 creadas"
  value       = aws_instance.mi_instancia_elb[*].private_ip
}

output "zona_disponibilidad" {
  description = "Zonas de disponibilidad de las instancias EC2 creadas"
  value       = aws_instance.mi_instancia_elb[*].availability_zone
}

output "sg_ec2_id" {
  description = "ID del Security Group para las instancias EC2"
  value       = aws_security_group.mi-sg-ec2.id
}

output "sg_elb_id" {
  description = "ID del Security Group para el ELB"
  value       = aws_security_group.mi-sg-elb.id
}
