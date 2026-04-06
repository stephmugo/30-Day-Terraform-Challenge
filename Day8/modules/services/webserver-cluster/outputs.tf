output "alb_dns_name" {
  description = "Public DNS name of the Application Load Balancer"
  value       = "http://${aws_lb.web_lb.dns_name}"
}
output "alb_security_group_id" {
  description = "Security Group ID for the ALB"
  value       = aws_security_group.alb_sg.id 
}
output "instance_security_group_id" {
  description = "The ID of the instance security group"
  value       = aws_security_group.instance_sg.id
}