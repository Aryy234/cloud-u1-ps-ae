provider "aws" {
  region = "us-east-1" # Region donde se desplegaran los recursos
}

//Crear un security group EC2
resource "aws_security_group" "mi-sg-ec2" {
    name = "mi-security-group-terraform-ec2"
    description = "grupo de seguridad para mi terraform ec2"
    vpc_id = "vpc-09ffffa328714b7dd"

}

//Crear un security group para el ELB
resource "aws_security_group" "mi-sg-elb" {
    name = "mi-security-group-terraform-elb"
    description = "grupo de seguridad para mi terraform elb"
    vpc_id = "vpc-09ffffa328714b7dd"

}

//Tarea: Crear las reglas de entrada y salida mas las instancias tanto para EC2 como para el ELB
//Crear las 3 instancias EC2 con el security group creado
//Entonces tenemos SG para EC2 y SG para ELB, ahora debemos crear las reglas de entrada y salida para cada uno de ellos
//No crear ELB