resource "aws_iam_role" "app-role" {
  name = "app-ec2-role"
  assume_role_policy = jsonencode({
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": [
                "sts:AssumeRole"
            ],
            "Principal": {
                "Service": [
                    "ec2.amazonaws.com"
                ]
            }
        }
    ]
})
}

resource "aws_iam_role_policy_attachment" "app-ssm" {
  role = aws_iam_role.app-role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy" "app_parameter_access" {
  name = "app-parameter-access"
  role = aws_iam_role.app-role.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "Statement1"
        Effect = "Allow"

        Action = [
          "ssm:GetParameter",
          "ssm:GetParameters"
        ]

        Resource = [
          aws_ssm_parameter.dockerhub_token.arn,
          aws_ssm_parameter.dockerhub_username.arn
        ]
      }
    ]
  })
}

resource "aws_iam_role" "monitoring-role" {
  name = "monitoring-ec2-role"
  assume_role_policy = jsonencode({
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": [
                "sts:AssumeRole"
            ],
            "Principal": {
                "Service": [
                    "ec2.amazonaws.com"
                ]
            }
        }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "monitoring-ssm" {
  role = aws_iam_role.monitoring-role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy" "monitoring_describe_ec2" {
  name = "monitoring-describe-ec2"
  role = aws_iam_role.monitoring-role.id
  policy = jsonencode({
	"Version": "2012-10-17",
	"Statement": [
		{
			"Sid": "Statement1",
			"Effect": "Allow",
			"Action": [
				"ec2:DescribeInstances"
			],
			"Resource": [
				"*"
			]
		}
	]
})
}

resource "aws_iam_role_policy" "monitoring_s3" {
  name = "monitoring-s3-transfer"
  role = aws_iam_role.monitoring-role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "s3:GetObject"
      ]
      Resource = "${aws_s3_bucket.ansible_transfers.arn}/*"
    }]
  })
}

resource "aws_iam_role" "packer-build" {
  name = "packer-build-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = "sts:AssumeRole"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "packer-ssm" {
  role = aws_iam_role.packer-build.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "app-profile" {
  name = "app-ec2-profile"
  role = aws_iam_role.app-role.name
}
resource "aws_iam_instance_profile" "monitoring-profile" {
  name = "monitoring-ec2-profile"
  role = aws_iam_role.monitoring-role.name
}

resource "aws_iam_instance_profile" "packer-profile" {
  name = "packer-ec2-profile"
  role = aws_iam_role.packer-build.name
}