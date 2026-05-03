# Trendo infra

Terraform for the Trendo single-environment AWS deployment.

## Stack

- **Account:** `537359336804` (cloverandfox)
- **Region:** `eu-west-1` (Ireland)
- **State:** S3 `trendo-tf-state-537359336804`, key `trendo/terraform.tfstate`, lock table `trendo-tf-lock`
- **Profile:** `trendo` (local AWS CLI profile, IAM user `trendo-cli`)

## Run

```sh
cd infra/
terraform init
terraform plan
terraform apply
```

## Layout

- `versions.tf` — Terraform + provider version pins
- `backend.tf` — S3 + DynamoDB state backend
- `providers.tf` — AWS provider config (region, profile, default tags)
- `main.tf` — root module (currently just data sources)

Modules for VPC, RDS, ElastiCache, MQ, ECS, ALB, Route53 land in subsequent phases — see `/DEPLOYMENT_PLAN.md`.
