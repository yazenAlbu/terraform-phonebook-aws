resource "aws_iam_role" "phonebook" {
  name_prefix = "phonebook-app-"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "phonebook_secrets" {
  role = aws_iam_role.phonebook.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = "secretsmanager:GetSecretValue"
      Resource = [
        aws_db_instance.phonebook.master_user_secret[0].secret_arn,
        var.app_secret_arn,
      ]
    }]
  })
}

resource "aws_iam_instance_profile" "phonebook" {
  name_prefix = "phonebook-app-"
  role        = aws_iam_role.phonebook.name
}
