packer {
  required_plugins {
    amazon = {
      version = ">= 1.3.0"
      source  = "github.com/hashicorp/amazon"
    }
    ansible = {
      version = ">= 1.1.0"
      source  = "github.com/hashicorp/ansible"
    }
  }
}

variable "region" {
  type    = string
  default = "ap-south-1"
}

variable "subnet_id" {
  type        = string
  description = "the subnet id will be automatically fetched from terraform output"
}

variable "instance_type" {
  type    = string
  default = "t3.small"
}

locals {
  timestamp = formatdate("YYYYMMDD-hhmm", timestamp())
}

source "amazon-ebs" "al2023" {
  region                      = var.region
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  associate_public_ip_address = true
  iam_instance_profile        = "packer-ec2-profile"

  # used ssm here so no ssh connection through port 22
  communicator  = "ssh"
  ssh_username  = "ec2-user"
  ssh_interface = "session_manager"

  source_ami_filter {
    filters = {
      name                = "al2023-ami-2023.*-x86_64"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }
    owners      = ["amazon"]
    most_recent = true
  }

  ami_name     = "app-base-${local.timestamp}"
  imds_support = "v2.0"
  encrypt_boot = true

  launch_block_device_mappings {
    device_name           = "/dev/xvda"
    volume_size           = 20
    volume_type           = "gp3"
    delete_on_termination = true
  }

  tags = {
    Name = "app-base-${local.timestamp}"
    Role = "base-image"
  }
  snapshot_tags = {
    Name = "app-base-${local.timestamp}"
  }
}

build {
  sources = ["source.amazon-ebs.al2023"]

  provisioner "ansible" {
    playbook_file = "${path.root}/../ansible/playbooks/base-image.yml"
    user          = "ec2-user"
    ansible_env_vars = [
      "ANSIBLE_CONFIG=${path.root}/../ansible/ansible.cfg"
    ]
  }

  post-processor "manifest" {
    output = "manifest.json"
  }
}
