variable "region" {
  description = "Región de AWS donde se desplegarán los recursos"
  type        = string
  default     = "us-east-1"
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

  validation {
    condition     = length(var.password_db) >= 8 && !can(regex("[/@\" ]", var.password_db))
    error_message = "La contraseña debe tener al menos 8 caracteres y no puede contener /, @, comillas dobles ni espacios."
  }
}
