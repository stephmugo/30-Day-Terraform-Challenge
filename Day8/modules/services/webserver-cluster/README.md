# webserver-cluster

A reusable Terraform module that deploys a highly available, auto-scaled web server cluster on AWS behind an Application Load Balancer (ALB).

## Architecture

```
Internet
    │
    ▼
ALB (port 80)
    │  alb-sg: allows inbound 80 from 0.0.0.0/0
    ▼
Auto Scaling Group (EC2 instances, port 8080)
    │  instance-sg: allows inbound 8080 from alb-sg only
    ▼
Target Group (health check: GET / → 200)
```

Traffic flows from the internet to the ALB on port 80, which forwards to EC2 instances on port 8080. Instances only accept traffic from the ALB security group.

## Resources Created

| Resource | Description |
|---|---|
| `aws_security_group.alb_sg` | Security group for the ALB |
| `aws_security_group.instance_sg` | Security group for EC2 instances |
| `aws_security_group_rule.allow_http_inbound` | Allows port 80 inbound to ALB from anywhere |
| `aws_security_group_rule.allow_http_inbound_instance` | Allows port 8080 inbound to instances from ALB only |
| `aws_security_group_rule.allow_all_outbound_alb` | Allows all outbound from ALB |
| `aws_security_group_rule.allow_all_outbound_instance` | Allows all outbound from instances |
| `aws_launch_template.web-template` | Launch template using latest Amazon Linux 2 AMI |
| `aws_autoscaling_group.web_asg` | ASG spread across all default VPC subnets |
| `aws_lb.web_lb` | Internet-facing Application Load Balancer |
| `aws_lb_target_group.web_tg` | Target group with HTTP health checks |
| `aws_lb_listener.http` | Listener on port 80, forwards to target group |

## Usage

```hcl
module "webserver_cluster" {
  source = "../../modules/services/webserver-cluster"

  cluster_name         = "staging"
  instance_type        = "t2.micro"
  asg_min_size         = 2
  asg_max_size         = 5
  asg_desired_capacity = 2
}
```

## Inputs

| Name | Description | Type | Required |
|---|---|---|---|
| `cluster_name` | Name prefix for all cluster resources | `string` | yes |
| `instance_type` | EC2 instance type | `string` | yes |
| `asg_min_size` | Minimum number of instances in the ASG | `number` | yes |
| `asg_max_size` | Maximum number of instances in the ASG | `number` | yes |
| `asg_desired_capacity` | Desired number of instances in the ASG | `number` | yes |

## Outputs

| Name | Description |
|---|---|
| `alb_dns_name` | Public URL of the ALB (use this to access the cluster) |
| `asg_name` | Name of the Auto Scaling Group |
| `target_group_arn` | ARN of the ALB target group |
| `vpc_id` | ID of the default VPC used for deployment |
| `availability_zones` | List of AZs instances are spread across |
| `alb_security_group_id` | Security group ID of the ALB |
| `instance_security_group_id` | Security group ID of the EC2 instances |

## Notes

- Deploys into the **default VPC** and all its subnets across all available AZs.
- The AMI is fetched automatically from AWS SSM Parameter Store (latest Amazon Linux 2).
- Instances run a simple Python HTTP server (`python3 -m http.server 8080`) serving `Hello, World`.
- The ASG uses ELB health checks — unhealthy instances are automatically replaced.
- The launch template uses `create_before_destroy` to enable zero-downtime updates.
