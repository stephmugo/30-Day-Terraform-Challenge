provider "aws" {
  region = "us-east-2"
}

data "aws_ssm_parameter" "amzn2_ami" {
  name = "/aws/service/ami-amazon-linux-latest/amzn2-ami-hvm-x86_64-gp2"
}

data "aws_vpc" "default" {
  default = true 
}

data "aws_availability_zones" "all" {}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

resource "aws_security_group" "alb_sg" {
  name = "alb-sg"
  description = "Allow HTTP inboud to ALB"
  vpc_id = data.aws_vpc.default.id

  ingress {
    description = "HTTP from internet"
    from_port   = var.app_port
    to_port     = var.app_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
 
  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
 
  tags = {
    Name = "alb-sg"
  }
}

resource "aws_security_group" "instance_sg" {
  name = "instance-sg"
  description = " Allow HTTP from ALB. all outbound"
  vpc_id  = data.aws_vpc.default.id

  ingress {
    from_port   = var.server_port
    to_port     = var.server_port
    protocol    = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
 
  tags = {
    Name = "instance-sg"
  }
}

resource "aws_launch_template" "web-template" {
  image_id      = data.aws_ssm_parameter.amzn2_ami.value
  name_prefix   = "web-lt-"
  instance_type = var.instance_type

  vpc_security_group_ids = [aws_security_group.instance_sg.id]

  user_data = base64encode(<<-EOF
              #!/bin/bash
              echo "Hello, World" > index.html
              nohup python3 -m http.server ${var.server_port} &
              EOF
            )

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "web-server"
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}


resource "aws_lb" "web_lb" {
  name = "web-lb"
  internal = false
  load_balancer_type = "application"
  security_groups = [aws_security_group.alb_sg.id]
  subnets = data.aws_subnets.default.ids

  tags = {
    Name = "web-cluster-alb"
  }
}

resource "aws_lb_target_group" "web_tg" {
  name = "web-tg"
  port = var.server_port
  protocol = "HTTP"
  vpc_id = data.aws_vpc.default.id

  health_check {
    enabled             = true
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

 
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.web_lb.arn
  port = var.app_port
  protocol = "HTTP"
 
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web_tg.arn
  }
}

resource "aws_autoscaling_group" "web_asg" {
  name = "web-sg"
  max_size = var.asg_max_size
  min_size = var.asg_min_size
  desired_capacity = var.asg_desired_capacity
  vpc_zone_identifier = data.aws_subnets.default.ids

  launch_template {
    id = aws_launch_template.web-template.id
    version = "$Latest"
  }

  target_group_arns = [aws_lb_target_group.web_tg.arn]

  # Use ELB health checks so unhealthy instances are replaced
  health_check_type         = "ELB"
  health_check_grace_period = 60


  tag {
    key                 = "Name"
    value               = "web-server"
    propagate_at_launch = true
  }

  lifecycle {
    create_before_destroy = true
  }
}
