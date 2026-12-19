resource "aws_lb" "alb" {
  name = "app-alb"
  internal = false
  load_balancer_type = "application"
  security_groups = [ aws_security_group.alb.id ]
  subnets = aws_subnet.public_subnet[*].id 

}

resource "aws_lb_target_group" "targetgroup" {
    count = 2
    name = count.index == 0 ? "blue-tg" : "green-tg"
    port = 8080
    target_type = "instance"
    vpc_id = aws_vpc.main.id
    protocol = "HTTP"

    health_check {
      path = "/health"
      protocol = "HTTP"
      matcher = "200"
      healthy_threshold = 2
      unhealthy_threshold = 2
      interval = 30
      timeout = 5
    }

    deregistration_delay = 45

    tags = {
      "nanme" = count.index == 0 ? "blue-tg" : "green-tg" 
    }

}

resource "aws_lb_listener" "alb-listener" {
    load_balancer_arn = aws_lb.alb.arn
    port = 80
    protocol = "HTTP"

    default_action {
      type = "forward"
      target_group_arn = aws_lb_target_group.targetgroup[0].arn
    }

    lifecycle {
    ignore_changes = [default_action]
    }
}

resource "aws_alb_listener" "test" {
  load_balancer_arn = aws_lb.alb.arn
  port = 8000
  protocol = "HTTP"

  default_action {
     type = "forward"
     target_group_arn = aws_lb_target_group.targetgroup[0].arn
  }

  lifecycle {
    ignore_changes = [default_action]
  }
}