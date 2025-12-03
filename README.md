# Ansible Labs + Terraform Bootstrap

Ce repo crée une instance EC2 pour jouer avec Ansible, puis déploie une config de base (htop, dossier outillage) et une stack nginx via un rôle. Les hooks pré-commit ajoutent un filet de sécurité (lint, checkov, yamllint, ansible-lint).

## Structure
- `infra/` : Terraform pour provisionner l’EC2 (VPC par défaut, SG, rôle IAM SSM).
- `labs/` : Inventaire Ansible + playbooks (`site.yml` pour le socle v1 des labs 1/2, `site-nginx.yml` pour la v2 avec rôle nginx).
- `.pre-commit-config.yaml` : lint/scan infra + Ansible.

## Prérequis
- Terraform ≥ 1.6, Ansible ≥ 2.17.
- Python 3.11 (pour les hooks), `pre-commit` installé.
- AWS credentials valides via un profil (ex. `aws sso login --profile mon-profil`) ayant les droits IAM/EC2/VPC, et une keypair existante (nom dans `infra/terraform.tfvars`).
- SSH privé dans `~/.ssh/` correspondant à la keypair.

## Démarrage rapide
1) Installer les hooks (optionnel mais recommandé) :
```bash
pre-commit install
```
2) Provisionner l’EC2 :
```bash
cd infra
# Mets à jour infra/terraform.tfvars (my_ip_cidr, ssh_key_name, ssh_private_key_filename)
terraform init
terraform apply
```
3) Récupérer l’IP et la commande SSH :
```bash
terraform output
```
4) Préparer l’inventaire Ansible `labs/inventory.ini` avec l’IP publique (user Ubuntu par défaut) et la clé privée :
```ini
[webserver]
webserver1 ansible_host=XX.XX.XX.XX ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/ansible-lab.pem
```
5) Vérifier la connexion :
```bash
cd labs
ansible webserver -i inventory.ini -m ping
```
6) Déployer le socle :
```bash
ansible-playbook -i inventory.ini site.yml --check --diff
ansible-playbook -i inventory.ini site.yml
```
7) Déployer nginx :
```bash
ansible-playbook -i inventory.ini site-nginx.yml --check --diff
ansible-playbook -i inventory.ini site-nginx.yml
```
   Ou utiliser le script pipeline : `./site-simulation-pipeline.sh`.

## Qualité et sécurité
- Lancer tous les hooks : `pre-commit run -a`.
- Checkov scanne Terraform/Ansible, ansible-lint et yamllint renforcent les playbooks, terraform validate/tflint sécurisent le code infra.
- Seul ignore Checkov actuel : `#checkov:skip=CKV_AWS_88` sur l’EC2 pour conserver une IP publique (SSH direct depuis le laptop pour le lab). Supprime l’IP publique si tu veux lever ce skip.

## Nettoyage
```bash
cd infra
terraform destroy
```
