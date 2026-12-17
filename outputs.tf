output "arns_par_equipe" {
  description = "arn de chaque equipe"
  value       = { for equipe, arn in module.bucket_equipe : equipe => arn.arns_par_bucket }
}
