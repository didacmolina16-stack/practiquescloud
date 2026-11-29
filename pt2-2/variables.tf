variable "region" {
  description = "Regió d'AWS"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "Bloc d'adreces de la VPC-03"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_a_cidr" {
  description = "CIDR de la Public Subnet A (us-east-1a)"
  type        = string
  default     = "10.0.1.0/24"
}

variable "subnet_b_cidr" {
  description = "CIDR de la Public Subnet B (us-east-1b)"
  type        = string
  default     = "10.0.2.0/24"
}

variable "instance_type" {
  description = "Tipus d'instància EC2"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "Parell de claus SSH existent a AWS (vockey al Learner Lab)"
  type        = string
  default     = "vockey"
}
