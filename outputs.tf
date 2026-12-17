output "arns_par_equipe" {
  description = "arn de chaque equipe"
  value       = { for equipe, arn in module.bucket_equipe : equipe => arn.arns_par_bucket }
}

output "arn_bucket_securite" {
  description = "arn bucket de securite"
  value       = data.aws_s3_bucket.bucket_secu.arn
}

