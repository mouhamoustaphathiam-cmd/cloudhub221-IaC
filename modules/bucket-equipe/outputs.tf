output "nom_du_bucket" {
  description = "value"
  value       = aws_s3_bucket.this.bucket
}

output "arns_par_bucket" {
  description = "value"
  value       = aws_s3_bucket.this.arn

}

output "retention_jours" {
  value = var.retention_jours
}