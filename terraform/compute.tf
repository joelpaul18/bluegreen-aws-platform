
resource "aws_launch_template" "blue-green" {
  count = 2

  name = count.index == 0 ? "blue-lt" : "green-lt"

  image_id      = data.aws_ami.al2023.id
  instance_type = var.instance_type

  iam_instance_profile {
    name = aws_iam_instance_profile.app-profile.name
  }

  vpc_security_group_ids = [
    aws_security_group.app.id
  ]

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_type = "gp3"
      volume_size = 20
      encrypted   = true
    }
  }

  lifecycle {
    ignore_changes = [
      image_id,
      user_data,
      tag_specifications
    ]
  }
}


resource "aws_autoscaling_group" "asg-blue-green" {
  count = 2

  name = count.index == 0 ? "blue-asg" : "green-asg"

  metrics_granularity = "1Minute"
  enabled_metrics     = ["GroupDesiredCapacity", "GroupInServiceInstances"] #it willl allow allow to collect metrix

  min_size         = 0
  max_size         = 0
  desired_capacity = 0

  vpc_zone_identifier = [
    aws_subnet.public_subnet[0].id,
    aws_subnet.public_subnet[1].id
  ]

  health_check_type = "ELB"
  health_check_grace_period = 300

  target_group_arns = [
    aws_lb_target_group.targetgroup[count.index].arn
  ]

  launch_template {
    id = aws_launch_template.blue-green[count.index].id

    version = "$Latest"
  }

  lifecycle {
    ignore_changes = [
      desired_capacity,
      min_size,
      launch_template,
      max_size
    ]
  }
}
