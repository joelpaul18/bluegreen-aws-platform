output "alb-arn" {
  value = aws_lb.alb.dns_name
}

output "blue-asg" {
  value = aws_autoscaling_group.asg-blue-green[0].name
}

output "green-asg" {
  value = aws_autoscaling_group.asg-blue-green[1].name
}

output "target-group-blue" {
  value = aws_lb_target_group.targetgroup[0].name
}

output "target-group-green" {
  value = aws_lb_target_group.targetgroup[1].name
}

output "vpc" {
  value = aws_vpc.main.id
}

output "subnet" {
  value = aws_subnet.public_subnet[0].id
}
