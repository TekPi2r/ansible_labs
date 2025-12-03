#!/usr/bin/env bash
set -e
terraform fmt
terraform validate
terraform plan
terraform apply
