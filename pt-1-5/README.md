# Pt1.5 - Infraestructura a AWS amb Terraform

Pràctica de Cloud Computing (ASIX2) on es desplega una infraestructura bàsica
a AWS amb Terraform: una VPC amb subnets públiques i privades, un Internet
Gateway, un Security Group, instàncies EC2 i un bucket S3 condicional.

## Estructura

```
pt-1-5/
├── assets/        # Diagrama i captures de la infraestructura desplegada
├── README.md      # Aquest fitxer
├── main.tf        # Recursos principals
├── variables.tf   # Variables del projecte
├── outputs.tf     # Outputs del desplegament
└── provider.tf    # Configuració del proveïdor AWS
```

## Variables

| Variable | Tipus | Per defecte | Descripció |
|---|---|---|---|
| region | string | us-east-1 | Regió AWS |
| project_name | string | pt-1-5 | Nom del projecte |
| instance_count | number | 1 | Instàncies per tipus |
| subnet_count | number | 2 | Subnets per tipus |
| instance_type | string | t3.micro | Tipus d'instància |
| instance_ami | string | (AMI AL2023) | Imatge de la instància |
| create_s3_bucket | bool | true | Crea el bucket S3 |
| vpc_cidr | string | 10.0.0.0/16 | Xarxa de la VPC |
| my_ip | string | 0.0.0.0/0 | CIDR permès per SSH |

## Ús

```bash
terraform init
terraform validate
terraform plan
terraform apply -auto-approve
```

Per destruir els recursos:

```bash
terraform destroy -auto-approve
```

## Què es crea

- **Xarxa**: VPC 10.0.0.0/16, 2 subnets públiques i 2 privades generades amb
  `count` i `cidrsubnet` (sense solapament), Internet Gateway i taula de rutes
  pública associada a les subnets públiques.
- **Seguretat**: Security Group amb HTTP obert, SSH restringit a `my_ip`,
  ICMP només des de dins de la VPC i egress total.
- **Càlcul**: instàncies EC2 públiques (amb IP pública) i privades (sense),
  repartides per les subnets amb `count`.
- **Emmagatzematge**: bucket S3 opcional segons `create_s3_bucket`, amb accés
  públic bloquejat.

## Outputs

Després del desplegament, `terraform output` mostra els IDs de les instàncies,
les IPs públiques i privades i el nom del bucket S3.

## Captures

A `assets/` hi ha les captures del desplegament (VPC, subnets, instàncies EC2
i bucket S3) i el diagrama de la infraestructura.
