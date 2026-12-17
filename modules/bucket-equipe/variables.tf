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