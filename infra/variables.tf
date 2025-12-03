variable "aws_region" {
  description = "Region AWS"
  type        = string
  default     = "eu-west-3" # Paris, change si besoin
}

variable "my_ip_cidr" {
  description = "Ton IP publique en /32, ex: 1.2.3.4/32"
  type        = string
}

variable "ssh_key_name" {
  description = "Nom de la keypair AWS déjà créée (console)"
  type        = string
}

variable "ssh_private_key_filename" {
  description = "Nom du fichier de clé privée dans ~/.ssh/"
  type        = string
}

variable "instance_type" {
  description = "Type d'instance pour le lab"
  type        = string
  default     = "t3.micro"
}
