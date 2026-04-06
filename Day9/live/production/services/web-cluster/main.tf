provider "aws" {
  region = "us-east-2"
}

module "webserver_cluster" {
    source = "github.com/stephmugo/Terraform-Modules//modules/services/webserver-cluster?ref=v0.0.1"

    
    cluster_name = "webserver-prod"
    instance_type = "t3.small"
    asg_min_size = 2
    asg_max_size = 5
    asg_desired_capacity = 2
}

output "alb_dns_name" {
  value = module.webserver_cluster.alb_dns_name
}