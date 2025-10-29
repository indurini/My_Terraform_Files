

# 1. Application Load Balancer (ALB)
resource "aws_lb" "web_lb" {
  name               = "LoadBalancer-DevOps2"
  internal           = false
  load_balancer_type = "application"
  # CRITICAL FIX: Reference the new application security group
  security_groups    = [aws_security_group.app_servers_sg.id] 
  # Deploy across both public subnets for High Availability
  subnets            = [aws_subnet.main_a.id, aws_subnet.main_b.id]

  tags = {
    Name        = "Production-ALB"
    Environment = "Production"
  }
}

# 2. Target Group (TG)
# Defines where the ALB sends traffic (your web servers) and how it checks health.
resource "aws_lb_target_group" "web_tg" {
  name                      = "web-tg"
  port                      = 80
  protocol                  = "HTTP"
  vpc_id                    = aws_vpc.main.id
  load_balancing_algorithm_type = "round_robin"

  health_check {
    interval            = 30
    path                = "/"
    protocol            = "HTTP"
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

# 3. ALB Listener
# Listens on port 80 and forwards traffic to the Target Group.
resource "aws_lb_listener" "web_lb_listener" {
  load_balancer_arn = aws_lb.web_lb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web_tg.arn
  }
}

# 4. Target Group Attachments
# Attaching the two Production EC2 instances (web1 and web2) to the Target Group
resource "aws_lb_target_group_attachment" "web1_attachment" {
  target_group_arn = aws_lb_target_group.web_tg.arn
  target_id        = aws_instance.web1.id 
  port             = 80 
}

resource "aws_lb_target_group_attachment" "web2_attachment" {
  target_group_arn = aws_lb_target_group.web_tg.arn
  target_id        = aws_instance.web2.id
  port             = 80
}

