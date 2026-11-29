# practiquescloud

Repositori de pràctiques del mòdul optatiu **Cloud Computing** (ASIX2 – INS Provençana).

Alumne: **Dídac Molina Ramos**

## Contingut

| Pràctica | Descripció | Enllaç |
|---|---|---|
| **Pt1.4 – Ex1** | Primeres instàncies EC2 amb Terraform (2 × t3.micro, Amazon Linux 2023) | [`pt1-4-ex1/`](pt1-4-ex1/) |
| **Pt1.4 – Ex2** | VPC + 3 subxarxes + 6 instàncies EC2 (consola i Terraform) | [`pt1-4-ex2/`](pt1-4-ex2/) |
| **Pt2.2** | VPC-03 amb 2 subxarxes públiques, IGW, taula de rutes, SG i 2 EC2 | [`pt2-2/`](pt2-2/) |

## Entorn

- **Regió:** `us-east-1` (N. Virginia)
- **Proveïdor:** AWS (AWS Academy Learner Lab)
- **Key pair:** `vockey`
- **Terraform:** >= 1.5
- **AWS Provider:** ~> 5.0

## Estructura

```
practiquescloud/
├── README.md
├── .gitignore
├── pt1-4-ex1/
│   ├── assets/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── README.md
├── pt1-4-ex2/
│   ├── assets/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── README.md
└── pt2-2/
    ├── assets/
    ├── main.tf
    ├── variables.tf
    ├── outputs.tf
    └── README.md
```

## Comandes generals

Cada pràctica és un projecte Terraform independent. Per desplegar-ne una:

```bash
cd pt2-2          # o pt1-4-ex1 / pt1-4-ex2
terraform init
terraform plan
terraform apply -auto-approve
terraform destroy -auto-approve   # per no consumir crèdit del laboratori
```

> ⚠️ Recorda fer `terraform destroy` en acabar cada pràctica per alliberar els recursos del compte d'AWS Academy.
