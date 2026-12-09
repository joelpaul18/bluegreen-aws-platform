variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type = string
  default = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for public subnet"
  type = list(string)
  default = [
              "10.0.1.0/24",
              "10.0.2.0/24"
            ]
}

variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "ap-south-1"
}

variable "my_ip"{
  description = "my public ip"
  type = string
  default = "117.254.14.123"
}

variable "instance_type" {
  description = "instance type for launch template"
  type = string
  default = "t3.small"
}

variable "mon-instance_type" {
  description = "instance type of monitoring instance"
  type = string
  default = "t3.small"
}

variable "alarm-email" {
  description = "email adress for alarm"
  type = string
  default = "awsipsrkochi@gmail.com"
}

variable "minimum_instances" {
  description = "minimum instance that needed in a autoscalling group"
  default = 2
}