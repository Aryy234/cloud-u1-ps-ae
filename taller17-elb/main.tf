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

# Crear un security group para el ELB (ALB)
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

  vpc_security_group_ids      = [aws_security_group.mi-sg-ec2.id]
  user_data_replace_on_change = true

  user_data = <<-USERDATA
    #!/bin/bash

    dnf update -y
    dnf install -y httpd
    systemctl enable --now httpd

    # Declarar las variables
    IP=$(hostname -I)
    USUARIO=$(whoami)
    HOSTNAME=$(hostname)
    FECHA=$(date)

    # Pagina HTML (quitamos las comillas simples de EOF)
    cat > /var/www/html/index.html <<EOF
    <!DOCTYPE html>
    <html lang="es">
    <head>
    <meta charset="UTF-8">
    <title>Mi primera instancia EC2</title>
    </head>
    <body>
    <h1>Bienvenidos a AWS</h1>
    <h1>IP: $IP</h1>
    <h1>Usuario: $USUARIO</h1>
    <h1>Hostname: $HOSTNAME</h1>
    <h1>Fecha: $FECHA</h1>
    </body>
    </html>
    EOF
  USERDATA
}

# ==========================================================
# 5. Application Load Balancer (ALB) y Target Group
# ==========================================================

# Crear el ALB
resource "aws_lb" "mi_alb" {
  name = "mi-alb-terraform"
  # false: balanceador publico, true: balanceador interno
  internal           = false
  load_balancer_type = "application"
  ip_address_type    = "ipv4"
  security_groups    = [aws_security_group.mi-sg-elb.id]
  subnets            = var.subnet_ids

  tags = {
    Name = "mi-alb-terraform"
  }
}

# Crear el Target Group
resource "aws_lb_target_group" "mi_target_group" {
  name                          = "mi-target-group-terraform"
  port                          = 80
  protocol                      = "HTTP"
  protocol_version              = "HTTP1"
  target_type                   = "instance"
  vpc_id                        = var.vpc_id
  load_balancing_algorithm_type = "round_robin"

  health_check {
    //habilitar health check para el target group
    enabled = true

    //protocolo y puerto del health check
    path                = "/"
    interval            = 30    //tiempo preguntando si la instancia esta saludable
    timeout             = 5     //tiempo maximo de espera
    healthy_threshold   = 2     //numero de respuestas correctas para considerar la instancia saludable (rango AWS: 2-10)
    unhealthy_threshold = 2     //numero de respuestas incorrectas para considerar la instancia no saludable (rango AWS: 2-10)
    matcher             = "200" //rango de codigos HTTP que se consideran saludables

  }

  tags = {
    Name = "mi-target-group-terraform"
  }
}

// Asociar las instancias EC2 al Target Group
resource "aws_lb_target_group_attachment" "mi_target_group_attachment" {
  count = var.cantidad_instancias

  // Identificador ARN del Target Group que se asociaran a las instancias EC2
  target_group_arn = aws_lb_target_group.mi_target_group.arn

  // Identificador de la instancia EC2 que se asociara al Target Group
  target_id = aws_instance.mi_instancia_elb[count.index].id

  // Puerto de la instancia EC2 que se asociara al Target Group
  port = 80
}

//Creacion del Listener del ALB para HTTP (puerto 80)
resource "aws_lb_listener" "mi_listener" {

  // Identificador ARN del ALB que escuchara el Listener
  load_balancer_arn = aws_lb.mi_alb.arn

  // Puerto y protocolo del Listener
  port     = 80
  protocol = "HTTP"

  default_action {
    type             = "forward" //reenviar el trafico a un Target Group
    target_group_arn = aws_lb_target_group.mi_target_group.arn
  }
}
