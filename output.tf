output "bastion_host_public_ip" {
    description = "Public IP of the Bastion Host to connect via SSH"
    value       = "ssh -i mumbaihumair.pem ec2-user@${aws_instance.bastion_host.public_ip}"
}
output "app_server_private_ip" {
    description = "Private IP of the Application Server"
    value       = aws_instance.app_server.private_ip
}

output "rds_endpoint" {
    description = "Endpoint of the RDS instance"
    value       = aws_db_instance.app_db.endpoint
}

output "alb_dns_name" {
    description = "DNS name of the Application Load Balancer"
    value       = aws_lb.app_load_balancer.dns_name
}