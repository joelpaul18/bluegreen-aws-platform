resource "aws_ssm_parameter" "live_color" {
  name = "/app/live-color"
  description = "current color of appliction environment"
  type = "String"
  tier = "Standard"
  value = "none"

  lifecycle {
    ignore_changes = [value]  #it is used to tell to terraform that even if anyone outside change the value dont try to overwrite it
  }
}

resource "aws_ssm_parameter" "previous_color" {
  name = "/app/previous-color"
  description = "previous color of appliction environment"
  type = "String"
  tier = "Standard"
  value = "none"

  lifecycle {
    ignore_changes = [value]  
  }
}

resource "aws_ssm_parameter" "switch_time" { 
  name        = "/app/switch-time"
  description = "Timestamp of the last switch"
  type        = "String"
  tier        = "Standard"
  value       = "none"

  lifecycle {
    ignore_changes = [value]
  }
}

resource "aws_ssm_parameter" "dockerhub_token" {
  name = "/app/dockerhub-token"
  description = "dockerhub token "
  type = "SecureString"
  tier = "Standard"
  value = "none"  #it should set with cli that is the safest option

  lifecycle {
    ignore_changes = [value]
  }
}

resource "aws_ssm_parameter" "dockerhub_username" {
  name  = "/app/dockerhub-username"
  type  = "String"
  value = "none"          # set it from the cli like docker hub token
  lifecycle { ignore_changes = [value] }
}