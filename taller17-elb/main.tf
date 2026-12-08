# Configuracion del proveedor AWS
provider "aws" {
  region = var.region # Region donde se desplegaran los recursos
}

# ==========================================================
# 1. Security Groups base (sin reglas inline para evitar ciclos)
# ==========================================================

# Crear un security group para las instancias EC2
resource "aws_security_group" "mi-sg-ec2" {
  name        = "mi-security-group-terraform-ec2"
  description = "grupo de seguridad para mi terraform ec2"
  vpc_id      = var.vpc_id
}

# Crear un security group para el ELB (el ELB no se crea aqui)
resource "aws_security_group" "mi-sg-elb" {
  name        = "mi-security-group-terraform-elb"
  description = "grupo de seguridad para mi terraform elb"
  vpc_id      = var.vpc_id
}

# ==========================================================
# 2. Reglas del Security Group del ELB (mi-sg-elb)
# ==========================================================

# Entrada HTTP (puerto 80) desde Internet hacia el ELB
resource "aws_vpc_security_group_ingress_rule" "entrada_http_elb" {
  security_group_id = aws_security_group.mi-sg-elb.id
  description       = "Permitir trafico HTTP desde Internet al ELB"

  ip_protocol = "tcp"
  from_port   = 80
  to_port     = 80
  cidr_ipv4   = "0.0.0.0/0"
}

# Entrada HTTPS (puerto 443) desde Internet hacia el ELB
resource "aws_vpc_security_group_ingress_rule" "entrada_https_elb" {
  security_group_id = aws_security_group.mi-sg-elb.id
  description       = "Permitir trafico HTTPS desde Internet al ELB"

  ip_protocol = "tcp"
  from_port   = 443
  to_port     = 443
  cidr_ipv4   = "0.0.0.0/0"
}

# Salida HTTP (puerto 80) desde el ELB unicamente hacia el SG de las instancias EC2
resource "aws_vpc_security_group_egress_rule" "salida_elb_a_ec2" {
  security_group_id = aws_security_group.mi-sg-elb.id
  description       = "Permitir reenvio HTTP y Health Checks del ELB hacia las instancias EC2"

  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
  referenced_security_group_id = aws_security_group.mi-sg-ec2.id
}

# ==========================================================
# 3. Reglas del Security Group de las instancias EC2 (mi-sg-ec2)
# ==========================================================

# Entrada SSH (puerto 22) para administracion de las instancias EC2
resource "aws_vpc_security_group_ingress_rule" "entrada_ssh_ec2" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  description       = "Permitir acceso SSH a las instancias EC2"

  ip_protocol = "tcp"
  from_port   = 22
  to_port     = 22
  cidr_ipv4   = "0.0.0.0/0"
}

# Entrada HTTP (puerto 80) unicamente desde el Security Group del ELB
resource "aws_vpc_security_group_ingress_rule" "entrada_http_desde_elb" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  description       = "Permitir trafico HTTP unicamente desde el ELB"

  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
  referenced_security_group_id = aws_security_group.mi-sg-elb.id
}

# Salida libre a Internet (todo el trafico) para actualizaciones e instalacion de paquetes
resource "aws_vpc_security_group_egress_rule" "salida_internet_ec2" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  description       = "Permitir todo el trafico saliente hacia Internet"

  ip_protocol = "-1"
  cidr_ipv4   = "0.0.0.0/0"
}

# ==========================================================
# 4. Instancias EC2 (3 instancias asociadas a mi-sg-ec2)
# ==========================================================

resource "aws_instance" "mi_instancia_elb" {
  ami           = var.ami_id
  instance_type = var.tipo_instancia
  key_name      = var.nombre_llave
  count         = var.cantidad_instancias

  tags = {
    Name = "Mi instancia ELB - ${count.index + 1}"
  }

  vpc_security_group_ids = [aws_security_group.mi-sg-ec2.id]
}
