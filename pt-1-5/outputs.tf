# Outputs del projecte pt-1-5

# IDs de totes les instàncies (públiques i privades).
output "instance_ids" {
  description = "IDs de totes les instàncies"
  value       = concat(aws_instance.public[*].id, aws_instance.private[*].id)
}

# IPs públiques de les instàncies públiques.
output "instance_public_ips" {
  description = "IPs públiques de les instàncies públiques"
  value       = aws_instance.public[*].public_ip
}

# IPs privades de totes les instàncies.
output "instance_private_ips" {
  description = "IPs privades de totes les instàncies"
  value       = concat(aws_instance.public[*].private_ip, aws_instance.private[*].private_ip)
}

# Nom del bucket S3, protegit quan create_s3_bucket és fals.
output "s3_bucket_name" {
  description = "Nom del bucket S3 creat (null si no s'ha creat)"
  value       = try(aws_s3_bucket.this[0].bucket, null)
}
