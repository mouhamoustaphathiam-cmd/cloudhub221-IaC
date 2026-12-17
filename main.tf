provider "aws" {
  region = "us-east-1"
  default_tags {
    tags = {
      Entreprise       = "CloudHub221"
      GereParTerraform = "true"
      Owner            = "MM-THIAM"
    }

  }
}