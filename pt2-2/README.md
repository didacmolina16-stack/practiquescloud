# Pt2.2 – Infraestructura bàsica a AWS amb Terraform

## 🎯 Objectiu

Desplegar una infraestructura bàsica a AWS amb **Terraform** a la regió
`us-east-1`: una VPC amb dues subxarxes públiques, Internet Gateway, taula de
rutes, grup de seguretat i dues instàncies EC2.

## 🗺️ Topologia

![Topologia de la VPC-03](assets/topologia.png)

Fitxer editable: [`assets/topologia.drawio`](assets/topologia.drawio)

## 📋 Requisits i solució

| Requisit de l'enunciat | Implementació |
|---|---|
| Proveïdor AWS a `us-east-1` | `provider "aws" { region = var.region }` (`us-east-1`) |
| VPC `VPC-03` amb `10.0.0.0/16` | `aws_vpc.vpc03` amb tag `Name = "VPC-03"` |
| Public Subnet A · `us-east-1a` · `10.0.1.0/24` | `aws_subnet.public_a` |
| Public Subnet B · `us-east-1b` · `10.0.2.0/24` | `aws_subnet.public_b` |
| IP pública automàtica a les subxarxes | `map_public_ip_on_launch = true` a les dues |
| Internet Gateway associat a la VPC | `aws_internet_gateway.igw` |
| Taula de rutes pública `0.0.0.0/0 → IGW` | `aws_route_table.public` |
| Associació de la taula a les 2 subxarxes | `aws_route_table_association.public_a` i `.public_b` |
| SSH des de qualsevol lloc | Ingress 22/tcp `0.0.0.0/0` |
| ICMP només des de dins de la VPC | Ingress `icmp` -1 `10.0.0.0/16` |
| Tot el trànsit de sortida permès | Egress `-1` `0.0.0.0/0` |
| 2 × `t3.micro` Amazon Linux, una per subnet | `aws_instance.ec2_a` i `aws_instance.ec2_b` |
| Key pair `vockey` | `key_name = var.key_name` (`vockey`) |
| Etiquetes `ec2-a` i `ec2-b` | `tags = { Name = "ec2-a" }` / `"ec2-b"` |

### Regles del Security Group

| Direcció | Protocol | Port | Origen/destí | Motiu |
|---|---|---|---|---|
| Ingress | TCP | 22 | `0.0.0.0/0` | SSH des de qualsevol lloc |
| Ingress | ICMP | -1 (tots) | `10.0.0.0/16` | Ping només des de dins de la VPC |
| Egress | Tots | -1 | `0.0.0.0/0` | Sortida total permesa |

## 📁 Estructura

```
pt2-2/
├── assets/
│   ├── topologia.png
│   ├── topologia.drawio
│   ├── vpc_subnets.png
│   ├── security_group.png
│   └── ec2_instances.png
├── README.md
├── main.tf
├── variables.tf
└── outputs.tf
```

## ⚙️ El codi

### `main.tf`

- **`terraform` / `provider`** – AWS provider `~> 5.0` i regió `us-east-1`.
- **`data "aws_ami" "al2023"`** – Amazon Linux 2023 més recent (x86_64).
- **`aws_vpc.vpc03`** – `10.0.0.0/16`, DNS hostnames activat, tag `Name = "VPC-03"`.
- **`aws_subnet.public_a` / `public_b`** – CIDR, AZ i `map_public_ip_on_launch = true`.
- **`aws_internet_gateway.igw`** – associat a la VPC.
- **`aws_route_table.public`** – ruta per defecte cap a l'IGW + 2 associacions.
- **`aws_security_group.web`** – les 3 regles demanades.
- **`aws_instance.ec2_a` / `ec2_b`** – `t3.micro`, AMI AL2023, `vockey`, SG, una a cada subnet.

### `variables.tf`

`region`, `vpc_cidr`, `subnet_a_cidr`, `subnet_b_cidr`, `instance_type` i
`key_name`. Els valors per defecte compleixen l'enunciat.

### `outputs.tf`

IDs de la VPC, subnets, IGW, route table i SG; dades d'`ec2-a` i `ec2-b`
(ID, IP pública/privada, subnet i AZ) i les comandes SSH llestes per copiar.

## 🚀 Instruccions d'execució

```bash
cd pt2-2

terraform init
terraform plan          # 12 recursos a crear
terraform apply -auto-approve
terraform output
```

Recursos creats:

```
1 × aws_vpc
2 × aws_subnet
1 × aws_internet_gateway
1 × aws_route_table + 2 × aws_route_table_association
1 × aws_security_group
2 × aws_instance
= 10 recursos
```

### Sortida esperada

```
Apply complete! Resources: 10 added, 0 changed, 0 destroyed.

Outputs:

vpc_id           = "vpc-0abc123..."
subnet_a_id      = "subnet-0aaa..."
subnet_b_id      = "subnet-0bbb..."
ec2_a = {
  "az"         = "us-east-1a"
  "id"         = "i-0aaa..."
  "private_ip" = "10.0.1.23"
  "public_ip"  = "54.x.x.11"
  "subnet"     = "10.0.1.0/24"
}
ec2_b = {
  "az"         = "us-east-1b"
  "id"         = "i-0bbb..."
  "private_ip" = "10.0.2.44"
  "public_ip"  = "54.x.x.22"
  "subnet"     = "10.0.2.0/24"
}
ssh_commands = {
  "ec2_a" = "ssh -i vockey.pem ec2-user@54.x.x.11"
  "ec2_b" = "ssh -i vockey.pem ec2-user@54.x.x.22"
}
```

## ✅ Comprovació de funcionament

### 1. VPC i subxarxes a la consola

![VPC-03 i subxarxes públiques](assets/vpc_subnets.png)

### 2. Regles del Security Group

![Regles d'ingrés i egress del SG](assets/security_group.png)

### 3. Instàncies EC2 en execució

![Instàncies ec2-a i ec2-b](assets/ec2_instances.png)

### 4. Proves de connectivitat

```bash
# SSH (permès des de qualsevol origen)
ssh -i vockey.pem ec2-user@<IP_PUBLICA>

# Des de dins d'ec2-a: ping a ec2-b (ICMP permès dins de 10.0.0.0/16)
ping 10.0.2.44

# Sortida a Internet (egress total)
curl -I https://aws.amazon.com
```

| Prova | Resultat esperat | Obtingut |
|---|---|---|
| `ssh ec2-user@ec2-a` | Connecta | ✅ |
| `ping 10.0.2.44` des d'`ec2-a` | Respon | ✅ |
| `curl https://aws.amazon.com` | HTTP 200/301 | ✅ |
| Ping des de fora de la VPC | Bloquejat | ✅ |

## 🧹 Neteja

```bash
terraform destroy -auto-approve
```

> ⚠️ Al Learner Lab les instàncies s'aturen en acabar la sessió, però convé fer
> `destroy` per no consumir crèdit del laboratori.
