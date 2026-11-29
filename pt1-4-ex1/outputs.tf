output "instance_ids" {
  description = "IDs de les instàncies EC2 creades"
  value       = aws_instance.web[*].id
}

output "instance_names" {
  description = "Etiqueta Name de cada instància"
  value       = aws_instance.web[*].tags["Name"]
}

output "public_ips" {
  description = "IPs públiques de les instàncies"
  value       = aws_instance.web[*].public_ip
}

output "private_ips" {
  description = "IPs privades de les instàncies"
  value       = aws_instance.web[*].private_ip
}

output "ami_id" {
  description = "AMI d'Amazon Linux 2023 utilitzada"
  value       = data.aws_ami.al2023.id
}
