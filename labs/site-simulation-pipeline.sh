#!/usr/bin/env bash
set -e

echo "== Syntax check =="
ansible-playbook -i inventory.ini site-nginx.yml --syntax-check

echo "== Dry-run check/diff =="
ansible-playbook -i inventory.ini site-nginx.yml --check --diff -vv

echo "== Real deploy =="
ansible-playbook -i inventory.ini site-nginx.yml
