output "vpc_id" {
  description = "VPC ID"
  value       = module.network.vpc_id
}

output "ec2_public_ip" {
  description = "EC2 Public IP"
  value       = module.ec2.public_ip
}

output "ec2_public_dns" {
  description = "EC2 Public DNS"
  value       = module.ec2.public_dns
}

output "app_url" {
  description = "Application URL"
  value       = "http://${module.ec2.public_ip}"
}
