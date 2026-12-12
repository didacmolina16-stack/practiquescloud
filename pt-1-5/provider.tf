# Configuració del proveïdor AWS
# La regió s'agafa de la variable `region` per no hardcodejar-la.

terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region
}
