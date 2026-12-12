# Variables globals del projecte pt-1-5
# Cada variable té un tipus i un valor per defecte per poder desplegar
# sense passar cap paràmetre extra a `terraform apply`.

variable "region" {
  description = "Regió AWS on es despleguen els recursos"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Nom del projecte, usat en tags i en noms de recursos"
  type        = string
  default     = "pt-1-5"
}

variable "instance_count" {
  description = "Nombre d'instàncies per cada tipus de subnet"
  type        = number
  default     = 1
}

variable "subnet_count" {
  description = "Nombre de subnets per cada tipus (públiques i privades)"
  type        = number
  default     = 2
}

variable "instance_type" {
  description = "Tipus d'instància EC2"
  type        = string
  default     = "t3.micro"
}

variable "instance_ami" {
  description = "AMI d'Amazon Linux 2023 a us-east-1"
  type        = string
  default     = "ami-0f293769d5acd59b0"
}

variable "create_s3_bucket" {
  description = "Si és cert, es crea el bucket S3; si és fals, no es crea"
  type        = bool
  default     = true
}

variable "vpc_cidr" {
  description = "Xarxa de la VPC en notació CIDR"
  type        = string
  default     = "10.0.0.0/16"
}

variable "my_ip" {
  description = "CIDR permès per connectar per SSH (per defecte, totes les xarxes)"
  type        = string
  default     = "0.0.0.0/0"
}
