output "alb_dns_name" {
  description = "Public DNS name of the Application Load Balancer"
  value       = "http://${aws_lb.web_lb.dns_name}"
}
 
output "asg_name" {
  description = "Name of the Auto Scaling Group"
  value       = aws_autoscaling_group.web_asg.name
}
 
output "target_group_arn" {
  description = "ARN of the Target Group"
  value       = aws_lb_target_group.web_tg.arn
}
 
output "vpc_id" {
  description = "Default VPC used for deployment"
  value       = data.aws_vpc.default.id
}
 
output "availability_zones" {
  description = "AZs instances are spread across"
  value       = data.aws_availability_zones.all.names
}

output "alb_security_group_id" {
  description = "Security Group ID for the ALB"
  value       = aws_security_group.alb_sg.id 
}

output "instance_security_group_id" {
  description = "The ID of the instance security group"
  value       = aws_security_group.instance_sg.id
}