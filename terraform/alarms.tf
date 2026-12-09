resource "aws_sns_topic" "alert" {
  name = "blue-green-alert"
}

resource "aws_sns_topic_subscription" "alarm" {
  topic_arn = aws_sns_topic.alert.arn
  protocol = "email"
  endpoint = var.alarm-email
}

resource "aws_cloudwatch_metric_alarm" "alb_5xx" {
  alarm_name = "alb-server-errors"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  metric_name = "HTTPCode_ELB_5XX_Count"
  namespace   = "AWS/ApplicationELB"
  statistic   = "Sum"

  period              = 300
  evaluation_periods  = 1
  threshold           = 5

  dimensions = {
  LoadBalancer = aws_lb.alb.arn_suffix
  }

  alarm_actions = [
    aws_sns_topic.alert.arn
  ]  
}

resource "aws_cloudwatch_metric_alarm" "unhealthy_hosts" {
  count = 2

  alarm_name          = "unhealthy-hosts-${count.index == 0 ? "blue" : "green"}"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  metric_name = "UnHealthyHostCount"
  namespace   = "AWS/ApplicationELB"
  statistic   = "Maximum"

  period             = 60
  evaluation_periods = 2
  threshold          = 1

  dimensions = {
    LoadBalancer = aws_lb.alb.arn_suffix
    TargetGroup  = aws_lb_target_group.targetgroup[count.index].arn_suffix
  }

  alarm_actions = [
    aws_sns_topic.alert.arn
  ]
}

resource "aws_cloudwatch_metric_alarm" "asg_capacity" {
  count = 2

  alarm_name          = "asg-low-capacity-${count.index == 0 ? "blue" : "green"}"
  comparison_operator = "LessThanThreshold"

  metric_name = "GroupInServiceInstances"
  namespace   = "AWS/AutoScaling"
  statistic   = "Minimum"

  period             = 60
  evaluation_periods = 2
  threshold          = var.minimum_instances

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.asg-blue-green[count.index].name
  }

  alarm_actions = [
    aws_sns_topic.alert.arn
  ]
}