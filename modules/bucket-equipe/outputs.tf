output "nom_du_bucket" {
  description = "value"
  value       = aws_s3_bucket.this.bucket
}

output "arns_par_bucket" {
  description = "value"
  value       = aws_s3_bucket.this.arn

}