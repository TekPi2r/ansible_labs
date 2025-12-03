# Terraform (infra/)

Provisionne une instance EC2 pour les labs Ansible en s’appuyant sur le VPC par défaut.

## Ce qui est créé
- SG limité à ton IP (`my_ip_cidr`) pour SSH/HTTP, egress décrit.
- EC2 Ubuntu (IMDSv2 requis, monitoring détaillé, EBS optimisé + chiffré).
- Profil IAM avec AmazonSSMManagedInstanceCore.
- Outputs : IP publique (`ansible_lab_public_ip`) et commande SSH prête à l’emploi.

## Variables clés (`terraform.tfvars`)
- `aws_region` : région (par défaut eu-west-3).
- `my_ip_cidr` : ton IP en /32 pour restreindre le SG.
- `ssh_key_name` : nom de la keypair AWS existante.
- `ssh_private_key_filename` : fichier privé dans `~/.ssh/`.
- `instance_type` : ex. `t3.micro`.

## Usage
1) Authentifie-toi sur AWS avec le profil qui a les droits nécessaires (IAM/EC2/VPC) :
```bash
aws sso login --profile mon-profil
export AWS_PROFILE=mon-profil
```
2) Exécute Terraform :
```bash
cd infra
terraform init
terraform plan   # optionnel
terraform apply
terraform output
```

Nettoyage :
```bash
terraform destroy
```

## Checkov
- Ignore déclaré : `#checkov:skip=CKV_AWS_88` sur l’instance EC2 pour conserver une IP publique (accès SSH direct depuis la machine locale pour le lab). Retire l’IP publique si tu veux lever ce skip.
