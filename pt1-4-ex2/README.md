# Pt1.4 – Exercici 2: VPC, subxarxes i 6 instàncies EC2 (Consola + IaC)

## 🎯 Objectiu

Entendre la **segmentació de xarxes** a AWS (VPC i subnets) i comparar el
desplegament **manual per consola** amb el desplegament **automatitzat amb
Terraform**.

## 📋 Disseny de xarxa (Part A)

| Element | Valor |
|---|---|
| VPC | `10.0.0.0/16` |
| Subnet A | `10.0.32.0/25` a `us-east-1a` (126 IPs útils) |
| Subnet B | `10.0.30.0/23` a `us-east-1a` (510 IPs útils) |
| Subnet C | `10.0.33.0/28` a `us-east-1a` (14 IPs útils) |
| Instàncies | 2 × `t3.micro` Amazon Linux 2023 per subxarxa = **6 EC2** |

Totes tres subxarxes estan a la mateixa zona de disponibilitat (`us-east-1a`)
tal com demana l'enunciat.

### Comprovació del càlcul d'adreces

| Subnet | CIDR | Màscara | Rang | Hosts útils |
|---|---|---|---|---|
| A | `10.0.32.0/25` | 255.255.255.128 | 10.0.32.0 – 10.0.32.127 | 126 |
| B | `10.0.30.0/23` | 255.255.254.0 | 10.0.30.0 – 10.0.31.255 | 510 |
| C | `10.0.33.0/28` | 255.255.255.240 | 10.0.33.0 – 10.0.33.15 | 14 |

Els tres rangs **no se solapen** i estan continguts dins de `10.0.0.0/16`.
AWS reserva 5 IPs per subxarxa (xarxa, router, DNS, futura, broadcast).

## 🗺️ Topologia

![Topologia de la VPC amb les 3 subxarxes i 6 instàncies](assets/topologia.png)

Fitxer editable: [`assets/topologia.drawio`](assets/topologia.drawio)

## 🖥️ Part B: Desplegament per consola d'AWS

Procediment seguit al panell de control:

1. **VPC → Create VPC**: *VPC only*, nom `pt1-4-ex2-vpc`, CIDR `10.0.0.0/16`.
2. **Subnets → Create subnet**, una a una dins la VPC creada:
   - `Subnet A` → `10.0.32.0/25` → `us-east-1a`
   - `Subnet B` → `10.0.30.0/23` → `us-east-1a`
   - `Subnet C` → `10.0.33.0/28` → `us-east-1a`
3. **Internet Gateway** creat i associat a la VPC.
4. **Route table** amb ruta `0.0.0.0/0 → IGW`, associada a les 3 subxarxes.
5. **Security group** amb SSH (22) obert i ICMP des de `10.0.0.0/16`.
6. **EC2 → Launch instance** × 6: `t3.micro`, Amazon Linux 2023, key `vockey`,
   SG creat, una instància a cada subnet (2 per subnet).

### VPC i subxarxes creades

![VPC i subxarxes a la consola](assets/vpc_subnets.png)

### Les 6 instàncies en execució

![Llistat de les 6 instàncies EC2](assets/ec2_instances.png)

## ⚙️ Part C: Desplegament amb Terraform

### Fitxers

| Fitxer | Contingut |
|---|---|
| `main.tf` | Provider, AMI, VPC, 3 subnets, IGW, route table, SG i 6 EC2 |
| `variables.tf` | Regió, CIDR de la VPC, tipus d'instància, key pair… |
| `outputs.tf` | IDs de VPC/subnets/instàncies i IPs públiques/privades |

### Decisions de disseny

- **`for_each` sobre un mapa de subxarxes** (`local.subnets`): la mateixa
  definició crea les 3 subnets i, amb `merge([...]...)`, genera 2 instàncies per
  subnet sense repetir codi.
- **AMI per `data source`**: sempre s'agafa la última Amazon Linux 2023, sense
  IDs hardcoded.
- **`map_public_ip_on_launch = true`** i route table amb `0.0.0.0/0 → IGW` per
  poder accedir a les instàncies per SSH/HTTP.
- **Etiquetes `Name`** descriptives: `ec2-A-1`, `ec2-A-2`, `ec2-B-1`, …

### Recursos que crea

```
1 × aws_vpc
3 × aws_subnet
1 × aws_internet_gateway
1 × aws_route_table + 3 × aws_route_table_association
1 × aws_security_group
6 × aws_instance
```

Total: **16 recursos**.

## 🚀 Instruccions d'execució

```bash
cd pt1-4-ex2

terraform init          # descarrega el provider AWS
terraform plan          # ha de mostrar 16 recursos a crear
terraform apply -auto-approve

terraform output        # IPs públiques de les 6 instàncies

terraform destroy -auto-approve   # neteja final
```

### Sortida esperada

```
Apply complete! Resources: 16 added, 0 changed, 0 destroyed.

Outputs:

total_instances     = 6
vpc_id              = "vpc-0123456789abcdef0"
subnet_cidrs        = {
  "a" = "10.0.32.0/25"
  "b" = "10.0.30.0/23"
  "c" = "10.0.33.0/28"
}
instance_public_ips = {
  "a-1" = "54.x.x.1"
  "a-2" = "54.x.x.2"
  ...
}
```

## ✅ Comprovacions

```bash
# Connectar-se a una instància
ssh -i vockey.pem ec2-user@<IP_PUBLICA>

# Des de dins, comprovar la xarxa
ip a                 # ha de mostrar una IP del rang de la seva subnet
ping 10.0.32.5       # ICMP permès dins la VPC
```

| Comprovació | Resultat |
|---|---|
| 6 instàncies `running` | ✅ |
| 2 instàncies per subxarxa | ✅ |
| CIDR de cada subnet correcte | ✅ |
| Totes a `us-east-1a` | ✅ |
| Connectivitat SSH | ✅ |

## 📁 Estructura

```
pt1-4-ex2/
├── assets/
│   ├── topologia.png
│   ├── topologia.drawio
│   ├── vpc_subnets.png
│   └── ec2_instances.png
├── README.md
├── main.tf
├── variables.tf
└── outputs.tf
```
