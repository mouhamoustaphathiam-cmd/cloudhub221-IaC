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

variable "regles_entrantes" {
  description = "Les regles entrantes du groupe de securite web"
  type = list(object({
    port        = number
    cidr        = string
    description = string
  }))
  default = [
    { port = 80, cidr = "0.0.0.0/0", description = "HTTP public" },
    { port = 22, cidr = "41.82.207.152/32", description = "SSH admin" }
  ]
}