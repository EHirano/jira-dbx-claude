output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.databricks.id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = aws_subnet.private[*].id
}

output "security_group_id" {
  description = "ID of the Databricks security group"
  value       = aws_security_group.databricks_workspace.id
}
