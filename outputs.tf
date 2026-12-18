output "arns_par_equipe" {
  description = "arn de chaque equipe"
  value       = { for equipe, arn in module.stockage_equipe : equipe => arn.arns_par_bucket }
}

output "arn_bucket_securite" {
  description = "arn bucket de securite"
  value       = data.aws_s3_bucket.bucket_secu.arn
}

output "retention_par_equipe" {
  description = "nombres de jours de retention de chaque equipe"
  value       = { for equipe, ret in module.stockage_equipe : equipe => ret.retention_jours }
}