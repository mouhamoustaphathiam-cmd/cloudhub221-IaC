variable "env-deploie" {
  description = "environnement de chaque equipes"
  type        = string
  default     = "dev"
}

variable "equipes" {
  description = "les equipes de cloudhub221"
  type        = list(string)
  default     = ["finance", "logistique", "marketing"]
}