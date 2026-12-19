resource "aws_security_group" "monitoring" {
  name = "mon-sg"
  description = "security group for monitoring"
  vpc_id = aws_vpc.main.id

  ingress {
    from_port = 3000
    to_port = 3000
    protocol = "tcp"
    cidr_blocks = ["${var.my_ip}/32"]
  }

    egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    "name" = "mon-sg"
  }
}

resource "aws_security_group" "alb" {
    name = "alb-sg"
    description = "security group for alb"
    vpc_id = aws_vpc.main.id

    ingress {
        from_port = 80
        to_port = 80
        protocol = "tcp"
        cidr_blocks = [ "0.0.0.0/0" ]
    }

    ingress {
        from_port = 8000
        to_port = 8000
        protocol = "tcp"
        security_groups = [ aws_security_group.monitoring.id ]
    }

    egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

    tags = {
      "name" = "alb-sg"
    }
}

resource "aws_security_group" "app" {
  name = "app-sg"
  description = "security group for app"
  vpc_id = aws_vpc.main.id
  
  ingress {
    from_port = 8080
    to_port = 8080
    protocol = "tcp"
    security_groups = [ aws_security_group.monitoring.id , aws_security_group.alb.id ]
  }

  ingress {
    from_port = 9100
    to_port = 9100
    protocol = "tcp"
    security_groups = [ aws_security_group.monitoring.id ]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }


  tags = {
    "name" = "app-sg"
  }
}