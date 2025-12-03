# Ansible (labs/)

Playbooks pour configurer l’instance créée par Terraform : socle de base (`site.yml`) et rôle nginx (`site-nginx.yml`).

## Inventaire
Édite `inventory.ini` avec l’IP publique, l’utilisateur (`ubuntu` sur AMI Ubuntu) et la clé privée :
```ini
[webserver]
webserver1 ansible_host=XX.XX.XX.XX ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/ansible-lab.pem
```

## Playbooks
- `site.yml` : v1 des labs 1/2, met à jour le cache apt, installe htop, crée `/opt/tools`.
- `site-nginx.yml` : v2 plus avancée avec le rôle `roles/nginx` (installation nginx, template déployé, service démarré).

## Exécutions type
```bash
cd labs
# Sanity
ansible webserver -i inventory.ini -m ping

# Socle
ansible-playbook -i inventory.ini site.yml --syntax-check
ansible-playbook -i inventory.ini site.yml --check --diff
ansible-playbook -i inventory.ini site.yml

# Nginx
ansible-playbook -i inventory.ini site-nginx.yml --check --diff
ansible-playbook -i inventory.ini site-nginx.yml

# Pipeline quick run
./site-simulation-pipeline.sh
```

Astuce : cible un hôte ou un groupe avec `-l webserver1`, augmente la verbosité avec `-vvv`, et limite le parallélisme avec `-f 1` pour déboguer.

## Checkov
- Ansible : pas d’ignore actuellement. Si tu ajoutes des skips, note le motif dans le playbook et ici.
