variable "region" {
  description = "Región de AWS donde se desplegarán los recursos"
  type        = string
  default     = "us-east-1"
}

variable "vpc_id" {
  description = "ID de la VPC donde se crearán los Security Groups"
  type        = string
  default     = "vpc-09ffffa328714b7dd"
}

variable "subnet_ids" {
  description = "Lista de IDs de subredes para el Application Load Balancer"
  type        = list(string)
  default = [
    "subnet-01ff7df3b1cc6e132",
    "subnet-0e5928466566c79c0",
    "subnet-00613213e1fb3a0ed",
    "subnet-05572708f14155b1f",
    "subnet-01486953c531d9b86",
    "subnet-0edd91831e01541cc"
  ]
}

variable "ami_id" {
  description = "ID de la AMI para las instancias EC2"
  type        = string
  default     = "ami-0c230065b91270bc6"
}

variable "tipo_instancia" {
  description = "Tipo de instancia EC2"
  type        = string
  default     = "t2.micro"
}

variable "nombre_llave" {
  description = "Nombre del par de llaves SSH en AWS"
  type        = string
  default     = "mi-primera-llaves-ae"
}

variable "cantidad_instancias" {
  description = "Cantidad de instancias EC2 a crear"
  type        = number
  default     = 3
}
