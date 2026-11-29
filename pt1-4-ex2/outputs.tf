output "vpc_id" {
  description = "ID de la VPC creada"
  value       = aws_vpc.this.id
}

output "vpc_cidr" {
  description = "Bloc CIDR de la VPC"
  value       = aws_vpc.this.cidr_block
}

output "subnet_ids" {
  description = "IDs de les subxarxes (A, B, C)"
  value       = { for k, s in aws_subnet.this : k => s.id }
}

output "subnet_cidrs" {
  description = "CIDR de cada subxarxa"
  value       = { for k, s in aws_subnet.this : k => s.cidr_block }
}

output "instance_ids" {
  description = "IDs de les 6 instàncies EC2"
  value       = { for k, i in aws_instance.this : k => i.id }
}

output "instance_public_ips" {
  description = "IPs públiques de les 6 instàncies"
  value       = { for k, i in aws_instance.this : k => i.public_ip }
}

output "instance_private_ips" {
  description = "IPs privades de les 6 instàncies"
  value       = { for k, i in aws_instance.this : k => i.private_ip }
}

output "total_instances" {
  description = "Nombre total d'instàncies creades"
  value       = length(aws_instance.this)
}
