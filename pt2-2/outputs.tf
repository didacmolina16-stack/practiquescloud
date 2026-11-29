output "vpc_id" {
  description = "ID de la VPC-03"
  value       = aws_vpc.vpc03.id
}

output "subnet_a_id" {
  description = "ID de la Public Subnet A"
  value       = aws_subnet.public_a.id
}

output "subnet_b_id" {
  description = "ID de la Public Subnet B"
  value       = aws_subnet.public_b.id
}

output "internet_gateway_id" {
  description = "ID de l'Internet Gateway"
  value       = aws_internet_gateway.igw.id
}

output "route_table_id" {
  description = "ID de la taula de rutes pública"
  value       = aws_route_table.public.id
}

output "security_group_id" {
  description = "ID del grup de seguretat"
  value       = aws_security_group.web.id
}

output "ec2_a" {
  description = "Dades de la instància ec2-a"
  value = {
    id         = aws_instance.ec2_a.id
    public_ip  = aws_instance.ec2_a.public_ip
    private_ip = aws_instance.ec2_a.private_ip
    subnet     = aws_subnet.public_a.cidr_block
    az         = aws_subnet.public_a.availability_zone
  }
}

output "ec2_b" {
  description = "Dades de la instància ec2-b"
  value = {
    id         = aws_instance.ec2_b.id
    public_ip  = aws_instance.ec2_b.public_ip
    private_ip = aws_instance.ec2_b.private_ip
    subnet     = aws_subnet.public_b.cidr_block
    az         = aws_subnet.public_b.availability_zone
  }
}

output "ssh_commands" {
  description = "Comandes per connectar per SSH a cada instància"
  value = {
    ec2_a = "ssh -i vockey.pem ec2-user@${aws_instance.ec2_a.public_ip}"
    ec2_b = "ssh -i vockey.pem ec2-user@${aws_instance.ec2_b.public_ip}"
  }
}
