resource "aws_lb" "this" {
  name               = "alb-main"
  load_balancer_type = "application"
  subnets            = var.alb_subnets
  security_groups    = [var.alb_sg_id]

  enable_deletion_protection = false
  tags = {
    Name = "ALB"
  }
}
# ALB Module

resource "aws_lb_target_group" "lb-target-group" {
  name        = "alb-target-group"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "instance"
  health_check {
    path                = "/"
    protocol            = "HTTP"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 3
    unhealthy_threshold = 2
    matcher             = "200"
  }
  tags = {
    Name = "Target-Group"
  }
}
# Target Group Module

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.lb-target-group.arn
  }
}
# ALB Listener Module

resource "aws_autoscaling_attachment" "ags-attach" {
  autoscaling_group_name = var.asg_name
  lb_target_group_arn    = aws_lb_target_group.lb-target-group.arn
}
# Attach ASG to ALB