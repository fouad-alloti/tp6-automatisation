variable "nb_instances" {
  description = "Nombre de conteneurs web"
  type        = number
  default     = 2

  validation {
    condition     = var.nb_instances >= 1 && var.nb_instances <= 5
    error_message = "nb_instances doit être compris entre 1 et 5."
  }
}

variable "base_port" {
  description = "Premier port exposé sur l'hôte (8080, 8081, ...)"
  type        = number
  default     = 8080
}

variable "web_image" {
  description = "Image web construite avec Packer"
  type        = string
  default     = "tp/web:1.0"
}

variable "db_password" {
  description = "Mot de passe root de MariaDB"
  type        = string
  sensitive   = true
}
