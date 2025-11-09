resource "aws_lb" "main_alb" {
  name                       = "terraform-project-alb"
  internal                   = false
  load_balancer_type         = "application"
  security_groups            = [aws_security_group.alb.id]
  subnets                    = aws_subnet.public[*].id
  enable_deletion_protection = !var.is_in_development_environment

  tags = {
    Project     = "${var.tag_project}"
    Environment = "development"
  }
}


resource "aws_lb_target_group" "alb-target-group" {
  name        = "tf-example-lb-alb-tg"
  target_type = "instance"
  port        = 5000
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  health_check {
    enabled             = true
    interval            = 30
    path                = "/health"
    port                = "80"
    protocol            = "HTTP"
    timeout             = 10
    healthy_threshold   = 5
    unhealthy_threshold = 5
    matcher             = "200"
  }
}


resource "aws_lb_listener" "front_end" {
  load_balancer_arn = aws_lb.main_alb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type = "forward"

    forward {
      target_group {
        arn    = aws_lb_target_group.alb-target-group.arn
        weight = 1
      }
    }
  }
}


resource "aws_lb_target_group_attachment" "alb_tg" {
  target_group_arn = aws_lb_target_group.alb-target-group.arn
  target_id        = aws_instance.ec2.id
  port             = 5000
}
