variable "env-deploie" {
  description = "environnement de chaque equipes"
  type        = string
  default     = "dev"
}

variable "equipes" {
  description = "les equipes de cloudhub221"
  type        = list(string)
  default     = ["finance", "logistique", "marketing"]

  validation {
    condition     = alltrue([for equipe in var.equipes : contains(["finance", "logistique", "marketing", "rh", "it"], equipe)])
    error_message = "Equipe non autorisee. Valeurs permises : finance, marketing, logistique, rh, it."
  }
}

variable "retention_jours" {
  description = "retention des donnees"
  type        = map(number)
  default = {
    finance   = 365
    marketing = 90
  }

}