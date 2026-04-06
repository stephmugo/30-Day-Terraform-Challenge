provider "aws" {
  region = "us-east-2"
}

module "webserver_cluster" {
    source = "github.com/stephmugo/Terraform-Modules//modules/services/webserver-cluster?ref=v0.0.2"

    
    cluster_name = "webserver-dev"
    instance_type = "t3.micro"
    asg_min_size = 1
    asg_max_size = 3
    asg_desired_capacity = 1
}

output "alb_dns_name" {
  value = module.webserver_cluster.alb_dns_name
}
output "target_group_arn" {
  value = module.webserver_cluster.target_group_arn
}