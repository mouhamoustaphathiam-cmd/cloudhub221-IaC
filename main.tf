provider "aws" {
  region = "us-east-1"
  default_tags {
    tags = {
      Entreprise       = "CloudHub221"
      GereParTerraform = true
      Owner            = "MM-THIAM"
    }

  }
}
resource "random_id" "suffixe_buckets" {
  byte_length = 4
}

module "stockage_equipe" {
  source   = "./modules/bucket-equipe"
  for_each = toset(var.equipes)
  nom      = join("-", ["cloudhub221", each.value, var.env-deploie, random_id.suffixe_buckets.hex])
  tags = {
    equipes = each.value
  }
  retention_jours = lookup(var.retention_jours, each.value, 30)



}

data "aws_s3_bucket" "bucket_secu" {
  bucket = "cloudhub221-securite-logs-mmt"
  lifecycle {
    postcondition {
      condition     = self.bucket_region == "us-east-1"
      error_message = "le bucket de securite doit etre en us-east-1"
    }
  }
}