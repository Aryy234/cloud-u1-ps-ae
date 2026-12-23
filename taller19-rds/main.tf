provider "aws" {
  region = var.region # Region donde se desplegaran los recursos
}

# ==========================================
# VPC POR DEFECTO
# ==========================================
# Busca la VPC por defecto de la cuenta, asi no hay que copiar su ID a mano.
data "aws_vpc" "default" {
  default = true
}

# ==========================================
# SUBNETS (una por zona de disponibilidad)
# ==========================================
# Busca la subnet por defecto de cada zona dentro de la VPC,
# asi no hay que copiar IDs a mano.
data "aws_subnet" "por_zona" {
  for_each = toset(var.zonas_disponibilidad)

  vpc_id            = data.aws_vpc.default.id
  availability_zone = each.value
  default_for_az    = true
}

# ==========================================
# SECURITY GROUP
# ==========================================
resource "aws_security_group" "mi-sg-rds" {
  name        = "mi-security-group-rds"
  description = "Security Group PostgreSQL"
  vpc_id      = data.aws_vpc.default.id

  tags = {
    Name = "SG-RDS"
  }
}

# Permitir conexiones PostgreSQL solo desde la VPC
resource "aws_vpc_security_group_ingress_rule" "postgresql" {
  security_group_id = aws_security_group.mi-sg-rds.id
  cidr_ipv4         = data.aws_vpc.default.cidr_block
  from_port         = 5432
  to_port           = 5432
  ip_protocol       = "tcp"
}

# ==========================================
# DB SUBNET GROUP
# ==========================================
resource "aws_db_subnet_group" "mi-subnet-group" {
  name       = "mi-subnet-group-rds"
  subnet_ids = [for s in data.aws_subnet.por_zona : s.id]

  tags = {
    Name = "Mi-Subnet-Group-RDS"
  }
}

# ==========================================
# RDS MULTI-AZ CLUSTER
# ==========================================
resource "aws_rds_cluster" "mi-cluster" {
  cluster_identifier        = "mi-cluster-postgresql"
  engine                    = "postgres"
  engine_version            = "16"
  db_cluster_instance_class = var.clase_instancia_db

  # Almacenamiento (Multi-AZ cluster exige io1/io2/gp3 con IOPS)
  allocated_storage = 100
  storage_type      = "io1"
  iops              = 1000

  # Base de datos
  database_name   = var.nombre_base_datos
  master_username = var.usuario_db
  master_password = var.password_db
  port            = 5432

  # Zonas de disponibilidad
  availability_zones = var.zonas_disponibilidad

  # Configuracion de red
  db_subnet_group_name   = aws_db_subnet_group.mi-subnet-group.name
  vpc_security_group_ids = [aws_security_group.mi-sg-rds.id]
  publicly_accessible    = false

  # Backups y seguridad
  backup_retention_period = 1
  storage_encrypted       = true

  # Facilitar la eliminacion en el taller
  skip_final_snapshot = true
  deletion_protection = false

  tags = {
    Name = "Mi-Cluster-PostgreSQL"
  }

}

  resource "aws_db_cluster_snapshot" "mi-backup"{
        db_cluster_identifier = aws_rds_cluster.mi-cluster.id
        db_cluster_snapshot_identifier = "mi-snapshot-22122027"

  }


