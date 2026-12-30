resource "aws_sns_topic" "alert" {
  name = "blue-green-alert"
}

resource "aws_sns_topic_subscription" "alarm" {
  topic_arn = aws_sns_topic.alert.arn
  protocol = "email"
  endpoint = var.alarm-email
}

resource "aws_cloudwatch_metric_alarm" "target_5xx" {
  alarm_name = "alb-server-errors"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  metric_name = "HTTPCode_Target_5XX_Count"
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
  count               = 2
  alarm_name          = "asg-capacity-gap-${count.index == 0 ? "blue" : "green"}"
  comparison_operator = "GreaterThanThreshold"
  threshold           = 0
  evaluation_periods  = 10   
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alert.arn]

  metric_query {
    id          = "gap"
    expression  = "desired - inservice"
    label       = "Missing instances"
    return_data = true
  }
  metric_query {
    id = "desired"
    metric {
      metric_name = "GroupDesiredCapacity"
      namespace   = "AWS/AutoScaling"
      period      = 60
      stat        = "Maximum"
      dimensions  = { AutoScalingGroupName = aws_autoscaling_group.asg-blue-green[count.index].name }
    }
  }
  metric_query {
    id = "inservice"
    metric {
      metric_name = "GroupInServiceInstances"
      namespace   = "AWS/AutoScaling"
      period      = 60
      stat        = "Minimum"
      dimensions  = { AutoScalingGroupName = aws_autoscaling_group.asg-blue-green[count.index].name }
    }
  }
}