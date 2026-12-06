# Terraform Phonebook on AWS

## Private local configuration

Copy `.env.example` to a mode-0600 `.env` and set fresh, independent values for `DB_PASSWORD`, `MYSQL_ROOT_PASSWORD` (when running MySQL locally) and the Flask signing key `APP_SECRET_KEY`. Use your password manager or a cryptographic random generator. Each deployed instance must use the same signing key for that application.

## Write access

Search and view pages are public. Create, update and delete submissions require a separate random `PHONEBOOK_WRITE_TOKEN` set in the web process environment. The operator enters it in the password field on each management form. Leaving the variable unset disables writes. Use HTTPS or a protected tunnel before entering the token. For a shared production service, use individual operator identities and audit logs.


A personal DevOps portfolio project by **Yazen Albu**.

This project deploys a Python Flask phonebook application on AWS using Terraform. The infrastructure uses an Application Load Balancer, an Auto Scaling Group of EC2 instances, and an Amazon RDS MySQL database.

> Training note: this project is based on an ONDIA Academy training exercise and has been adapted, reorganized, and customized as a personal Terraform project by Yazen Albu.

## Architecture

```mermaid
flowchart LR
    U[User] --> ALB[Application Load Balancer]
    ALB --> EC2A[EC2 Instance]
    ALB --> EC2B[EC2 Instance]
    ASG[Auto Scaling Group] --> EC2A
    ASG --> EC2B
    EC2A --> RDS[(Amazon RDS MySQL)]
    EC2B --> RDS
```

## Main AWS Components

- Terraform
- AWS Provider
- Default VPC discovery
- Application Load Balancer
- Target Group and HTTP Listener
- Launch Template
- Auto Scaling Group
- Amazon EC2
- Amazon RDS MySQL
- Security Groups
- User Data bootstrap
- Python Flask
- Gunicorn

## Project Goals

- Deploy the same application automatically with Infrastructure as Code.
- Keep the web tier scalable through an Auto Scaling Group.
- Keep the database separated from the application instances.
- Allow traffic to EC2 only through the load balancer.
- Keep database access restricted to the application security group.
- Avoid storing AWS credentials or database passwords in Git.

## Planned Structure

```text
terraform-phonebook-aws/
├── app.py
├── init_db.py
├── requirements.txt
├── database/
│   └── init.sql
├── templates/
│   ├── index.html
│   ├── add-update.html
│   └── delete.html
├── provider.tf
├── data.tf
├── variables.tf
├── security-groups.tf
├── rds.tf
├── alb.tf
├── autoscaling.tf
├── outputs.tf
├── userdata.sh.tftpl
├── terraform.tfvars.example
└── README.md
```

## Deployment

The normal Terraform workflow will be:

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

After testing:

```bash
terraform destroy
```

## Security

Real secrets must never be committed to this repository.

RDS manages its master password in Secrets Manager. Terraform carries only the RDS secret ARN into the launch template. Supply `app_secret_arn` for a separately provisioned Secrets Manager JSON secret containing a random `APP_SECRET_KEY`. Omit `PHONEBOOK_WRITE_TOKEN` until protected management access is available. The instance role can retrieve exactly these two secrets. Use the AWS-managed Secrets Manager encryption key with the supplied policy. A customer-managed key needs a separately reviewed, key-specific decrypt grant. The app refreshes database credentials on a short cache and retries once on authentication failure. Restart the app processes after rotating application tokens or signing keys.

Existing snapshots of Terraform state, launch templates and cloud-init logs from earlier releases may still contain the former password. The new code does not erase earlier records. Review a plan before any deployment. The bootstrap clones the repository's default branch, so merge the runtime helper before using this template.

## Status

Repository structure and Terraform configuration are being prepared. AWS deployment validation is still pending.

## Author

**Yazen Albu**

- GitHub: https://github.com/yazenAlbu
- LinkedIn: https://www.linkedin.com/in/yazen-albu

For a writable cloud deployment, set `tls = { hostname = "phonebook.example.org", certificate_arn = "<regional ACM certificate ARN>" }` in your private Terraform inputs, point that hostname at the ALB, and configure the write token separately in Secrets Manager. HTTP redirects to the configured HTTPS hostname. With the default HTTP-only listener, the cloud app stays read-only.
