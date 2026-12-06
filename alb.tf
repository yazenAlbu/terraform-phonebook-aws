resource "aws_lb_target_group" "phonebook" {
  name        = "${var.project_name}-tg"
  port        = var.app_port
  protocol    = "HTTP"
  target_type = "instance"
  vpc_id      = data.aws_vpc.default.id

  health_check {
    enabled             = true
    path                = "/health"
    protocol            = "HTTP"
    port                = "traffic-port"
    matcher             = "200-399"
    healthy_threshold   = 2
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
  }

  tags = {
    Name = "${var.project_name}-tg"
  }
}

resource "aws_lb" "phonebook" {
  name               = "${var.project_name}-alb"
  internal           = false
  load_balancer_type = "application"
  ip_address_type    = "ipv4"

  security_groups = [aws_security_group.alb.id]
  subnets         = data.aws_subnets.default.ids

  tags = {
    Name = "${var.project_name}-alb"
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.phonebook.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = var.tls == null ? "forward" : "redirect"
    target_group_arn = var.tls == null ? aws_lb_target_group.phonebook.arn : null
    dynamic "redirect" {
      for_each = var.tls == null ? [] : [var.tls]
      content {
        protocol    = "HTTPS"
        host        = redirect.value.hostname
        port        = "443"
        status_code = "HTTP_301"
      }
    }
  }
}

resource "aws_lb_listener" "https" {
  count             = var.tls == null ? 0 : 1
  load_balancer_arn = aws_lb.phonebook.arn
  port              = 443
  protocol          = "HTTPS"
  certificate_arn   = var.tls.certificate_arn
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.phonebook.arn
  }
}
