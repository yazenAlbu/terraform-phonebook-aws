variable "aws_region" {
  description = "AWS Region used by the project."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefix used for AWS resource names and tags."
  type        = string
  default     = "yazen-terraform-phonebook"
}

variable "instance_type" {
  description = "EC2 instance type used by the Auto Scaling Group."
  type        = string
  default     = "t3.micro"
}

variable "app_port" {
  description = "Port used by the Flask/Gunicorn application."
  type        = number
  default     = 5000
}

variable "desired_capacity" {
  description = "Desired number of EC2 instances."
  type        = number
  default     = 2
}

variable "min_size" {
  description = "Minimum number of EC2 instances."
  type        = number
  default     = 1
}

variable "max_size" {
  description = "Maximum number of EC2 instances."
  type        = number
  default     = 3
}

variable "db_name" {
  description = "MySQL database name."
  type        = string
  default     = "phonebook_db"
}

variable "db_username" {
  description = "MySQL master username."
  type        = string
  default     = "phonebookadmin"
}

variable "app_secret_arn" {
  description = "ARN of an existing Secrets Manager JSON secret with APP_SECRET_KEY and optional PHONEBOOK_WRITE_TOKEN."
  type        = string
}

variable "db_instance_class" {
  description = "Amazon RDS instance class."
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  description = "RDS allocated storage in GiB."
  type        = number
  default     = 20
}

variable "repo_url" {
  description = "Public GitHub repository cloned by EC2 user data."
  type        = string
  default     = "https://github.com/yazenAlbu/terraform-phonebook-aws.git"
}

variable "tls" {
  description = "Optional HTTPS listener configuration. Point the hostname at the ALB and supply its ACM certificate in this region."
  type = object({
    certificate_arn = string
    hostname        = string
  })
  default = null
}
