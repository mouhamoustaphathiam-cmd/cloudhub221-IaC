variable "nom" {
  description = "nom des bucket"
  type        = string
}

variable "environnement" {
  description = "environnement de chaque compartiments"
  type        = string
  default     = "dev"

}

variable "tags" {
  description = "balise des bucket"
  type        = map(string)
  default     = {}

}

variable "retention_jours" {
  type = number
  validation {
    condition     = var.retention_jours >= 1
    error_message = "la retentions des donnees doit etre superieure a 1"
  }
}

variable "versioning_actif" {
  type    = bool
  default = true

}