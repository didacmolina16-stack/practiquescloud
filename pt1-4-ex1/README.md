# Pt1.4 – Exercici 1: Primeres instàncies EC2 amb Terraform

## 🎯 Objectiu

Iniciar-se en la **Infraestructura com a Codi (IaC)** amb Terraform, creant de forma
automatitzada **2 instàncies EC2** a AWS amb les especificacions demanades.

## 📋 Especificacions demanades

| Paràmetre | Valor |
|---|---|
| Tipus d'instància | `t3.micro` |
| Sistema operatiu | Amazon Linux 2023 |
| Regió | `us-east-1` |
| Nombre d'instàncies | 2 |
| Parell de claus | `vockey` (AWS Academy Learner Lab) |

## 🗺️ Topologia de xarxa

![Topologia de la pràctica Pt1.4 Ex1](assets/topologia.png)

Les dues instàncies es despleguen dins de la **VPC per defecte** del compte
(`172.31.0.0/16` al Learner Lab), cadascuna en una subxarxa diferent, amb IP
pública assignada i un grup de seguretat que permet SSH (22) i HTTP (80).

| Recurs | Nom / valor |
|---|---|
| VPC | VPC per defecte (`default`) |
| Subxarxes | 2 subxarxes per defecte (una per instància) |
| Security Group | `pt1-4-ex1-sg` |
| Instància 1 | `pt1-4-ex1-ec2-1` |
| Instància 2 | `pt1-4-ex1-ec2-2` |
| AMI | Amazon Linux 2023 (x86_64, la més recent) |

## 📁 Estructura de fitxers

```
pt1-4-ex1/
├── assets/
│   ├── topologia.png
│   ├── topologia.drawio
│   ├── terraform_apply.png
│   └── aws_ec2_console.png
├── README.md
├── main.tf
├── variables.tf
└── outputs.tf
```

## ⚙️ Descripció del codi

### `main.tf`

1. **`terraform` block** – fixa la versió mínima de Terraform (`>= 1.5.0`) i la
   versió del proveïdor AWS (`~> 5.0`).
2. **`provider "aws"`** – desplega a la regió indicada per la variable `region`
   (`us-east-1` per defecte).
3. **`data "aws_ami" "al2023"`** – cerca dinàmicament l'AMI més recent
   d'Amazon Linux 2023 (`al2023-ami-2023.*-x86_64`) propietat d'Amazon. Així el
   codi no queda lligat a un ID d'AMI concret.
4. **`data "aws_vpc" "default"` / `data "aws_subnets" "default"`** – obtenen la
   VPC per defecte i les seves subxarxes per no haver de crear xarxa.
5. **`aws_security_group.web`** – permet SSH (22/tcp) i HTTP (80/tcp) des de
   qualsevol origen i tot el trànsit de sortida.
6. **`aws_instance.web`** – amb `count = 2` crea les dues instàncies. Cada una
   agafa una subxarxa diferent gràcies a `element(...)`, assigna IP pública i
   instal·la Apache (`httpd`) via `user_data` per poder comprovar que responen.

### `variables.tf`

Paràmetres configurables: `region`, `project_name`, `instance_type`,
`instance_count` i `key_name`. Els valors per defecte ja compleixen l'enunciat,
de manera que no cal cap fitxer `terraform.tfvars`.

### `outputs.tf`

Mostra per pantalla els IDs, noms, IPs públiques i privades de les instàncies,
i l'AMI utilitzada.

## 🚀 Instruccions d'execució

### 1. Prerequisits

- Terraform >= 1.5 instal·lat (`terraform -version`).
- Credencials d'AWS configurades (variables d'entorn o `aws configure`).
- Parell de claus `vockey` existent al compte (al Learner Lab ja hi és).

```bash
export AWS_ACCESS_KEY_ID="..."
export AWS_SECRET_ACCESS_KEY="..."
export AWS_SESSION_TOKEN="..."
export AWS_DEFAULT_REGION="us-east-1"
```

### 2. Inicialitzar el projecte

```bash
cd pt1-4-ex1
terraform init
```

### 3. Revisar el pla

```bash
terraform plan
```

S'hi han de veure **3 recursos a crear**: 1 security group i 2 instàncies EC2.

### 4. Aplicar

```bash
terraform apply -auto-approve
```

Sortida esperada (resumida):

```
Apply complete! Resources: 3 added, 0 changed, 0 destroyed.

Outputs:

instance_ids = ["i-0a1b2c3d4e5f67890", "i-0f9e8d7c6b5a43210"]
instance_names = ["pt1-4-ex1-ec2-1", "pt1-4-ex1-ec2-2"]
public_ips = ["54.x.x.x", "3.x.x.x"]
```

![Terraform apply](assets/terraform_apply.png)

### 5. Comprovar a la consola d'AWS

A **EC2 → Instances** han d'aparèixer les dues instàncies `t3.micro` en estat
`running` amb Amazon Linux 2023:

![Instàncies a la consola d'AWS](assets/aws_ec2_console.png)

Prova de connectivitat:

```bash
curl http://<IP_PÚBLICA_1>
# <h1>pt1-4-ex1 - instancia 1</h1>
```

### 6. Destruir la infraestructura

```bash
terraform destroy -auto-approve
```

## ✅ Resultat

- 2 instàncies `t3.micro` amb Amazon Linux 2023 desplegades a `us-east-1`.
- Codi parametritzat, sense valors hardcoded de xarxa ni d'AMI.
- Diagrama de topologia fet amb draw.io (fitxer editable a `assets/topologia.drawio`).
