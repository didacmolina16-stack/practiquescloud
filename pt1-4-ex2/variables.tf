variable "region" {
  description = "Regió d'AWS"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefix per als noms i etiquetes dels recursos"
  type        = string
  default     = "pt1-4-ex2"
}

variable "vpc_cidr" {
  description = "Bloc d'adreces de la VPC principal"
  type        = string
  default     = "10.0.0.0/16"
}

variable "instance_type" {
  description = "Tipus d'instància EC2"
  type        = string
  default     = "t3.micro"
}

variable "instances_per_subnet" {
  description = "Nombre d'instàncies EC2 a desplegar a cada subxarxa"
  type        = number
  default     = 2
}

variable "key_name" {
  description = "Parell de claus SSH existent a AWS (vockey al Learner Lab)"
  type        = string
  default     = "vockey"
}
