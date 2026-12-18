variable "region" {
  description = "Región de AWS donde se desplegarán los recursos"
  type        = string
  default     = "us-east-1"
}

variable "vpc_id" {
  description = "ID de la VPC (por defecto) donde se crea el cluster RDS"
  type        = string
  default     = "vpc-09ffffa328714b7dd"
}

variable "vpc_cidr" {
  description = "Bloque CIDR de la VPC por defecto, permitido para conectarse a PostgreSQL"
  type        = string
  default     = "172.31.0.0/16"
}

variable "zonas_disponibilidad" {
  description = "Zonas de disponibilidad del cluster Multi-AZ (se requieren 3)"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

variable "clase_instancia_db" {
  description = "Clase de instancia de las instancias del cluster Multi-AZ"
  type        = string
  default     = "db.c6gd.medium"
}

variable "nombre_base_datos" {
  description = "Nombre de la base de datos inicial"
  type        = string
  default     = "midatabase"
}

variable "usuario_db" {
  description = "Usuario maestro de PostgreSQL"
  type        = string
  default     = "postgres"
}

variable "password_db" {
  description = "Contraseña del usuario maestro (se define en terraform.tfvars, no se sube a git)"
  type        = string
  sensitive   = true
}
