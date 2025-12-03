# ─────────────────────────────────────────
# Outputs pratiques
# ─────────────────────────────────────────

output "ansible_lab_public_ip" {
  description = "Public IP de l'instance pour SSH"
  value       = aws_instance.ansible_lab.public_ip
}

output "ssh_command" {
  description = "Commande SSH à utiliser depuis ton Mac"
  value       = "ssh -i ~/.ssh/${var.ssh_private_key_filename} ubuntu@${aws_instance.ansible_lab.public_ip}"
}
