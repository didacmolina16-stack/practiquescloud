variable "region" {
  description = "Regió d'AWS on es desplega la infraestructura"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefix que s'aplica als noms i etiquetes dels recursos"
  type        = string
  default     = "pt1-4-ex1"
}

variable "instance_type" {
  description = "Tipus d'instància EC2"
  type        = string
  default     = "t3.micro"
}

variable "instance_count" {
  description = "Nombre d'instàncies EC2 a crear"
  type        = number
  default     = 2
}

variable "key_name" {
  description = "Parell de claus SSH existent a AWS (vockey al Learner Lab)"
  type        = string
  default     = "vockey"
}
