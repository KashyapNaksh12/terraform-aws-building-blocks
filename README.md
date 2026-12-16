# terraform-aws-building-blocks

Terraform modules we use for the usual AWS stuff. Each folder under `modules/` is standalone. A few (cloudtrail, config, ecs-fargate, vpc) are built from the smaller modules at the bottom of the table, which you can also use on their own.

| Module | |
|--------|---|
| [vpc](modules/vpc) | VPC, subnets (public / private / db), IGW, NAT, S3 endpoint, flow logs |
| [security-group](modules/security-group) | SG with rules passed in as maps |
| [ec2](modules/ec2) | EC2 instance with SSM role, IMDSv2, encrypted EBS |
| [s3](modules/s3) | Private bucket with versioning, encryption, lifecycle rules |
| [iam-role](modules/iam-role) | IAM role for services, other accounts or GitHub Actions (OIDC) |
| [rds](modules/rds) | RDS postgres/mysql/mariadb, password kept in Secrets Manager |
| [alb](modules/alb) | ALB + target group, HTTP to HTTPS redirect if you give it a cert |
| [ecr](modules/ecr) | ECR repo with scanning and image cleanup |
| [lambda](modules/lambda) | Lambda function, role and log group |
| [dynamodb](modules/dynamodb) | DynamoDB table with GSIs, TTL, streams |
| [acm](modules/acm) | DNS-validated ACM certificate, records created in Route 53 if you give it a zone |
| [cloudfront](modules/cloudfront) | CloudFront in front of a private S3 bucket (OAC) or an ALB |
| [ecs-fargate](modules/ecs-fargate) | Fargate service with task definition, roles, logs, SG and autoscaling |
| [kms](modules/kms) | KMS key with rotation, alias and a key policy built from admin/user/service inputs |
| [secrets-manager](modules/secrets-manager) | Secrets Manager secret with optional value, rotation, replicas and resource policy |
| [ssm-parameters](modules/ssm-parameters) | Systems Manager Parameter Store strings and secure strings, keyed for stable plans |
| [sqs](modules/sqs) | SQS queue (standard or FIFO) with DLQ, encryption and SNS subscribe permissions |
| [sns](modules/sns) | SNS topic with locked-down policy, service publishers and subscriptions |
| [route53](modules/route53) | Public or private hosted zone, or records in an existing zone (alias, weighted, failover) |
| [elasticache](modules/elasticache) | Valkey/Redis replication group, encrypted, failover when it has replicas, slow log to CloudWatch |
| [efs](modules/efs) | Encrypted EFS with mount targets, access points, IA lifecycle and backups |
| [waf](modules/waf) | WAFv2 web ACL with AWS managed rules, IP block list, rate limit and logging, for ALB or CloudFront |
| [cloudwatch-alarms](modules/cloudwatch-alarms) | Ready-made alarms for RDS, ALB, ECS, Lambda and SQS plus custom ones, sent to SNS |
| [cloudwatch-log-group](modules/cloudwatch-log-group) | CloudWatch log group with retention, KMS encryption and destroy protection |
| [cloudwatch-dashboard](modules/cloudwatch-dashboard) | CloudWatch dashboard from a map of named widget definitions |
| [eventbridge](modules/eventbridge) | Custom event bus with event or schedule rules and configurable targets |
| [cloudtrail](modules/cloudtrail) | Multi-region trail with log validation, locked-down encrypted bucket, CloudWatch Logs and CIS security alarms |
| [config](modules/config) | AWS Config recorder, delivery bucket and a set of SOC2-related managed rules |
| [guardduty](modules/guardduty) | GuardDuty with protection plans, findings export and alerts to SNS |
| [security-hub](modules/security-hub) | Security Hub with FSBP and CIS standards, documented control exceptions, aggregation and alerts |
| [inspector](modules/inspector) | Inspector vulnerability scanning for EC2, ECR and Lambda with alerts |
| [backup](modules/backup) | AWS Backup vault, plan and tag-based selection, cross-region copies, vault lock, failure alerts |
| [account-baseline](modules/account-baseline) | Password policy, account S3 public access block, EBS encryption by default, Access Analyzer, contacts |
| [log-bucket](modules/log-bucket) | Private versioned S3 bucket for logs with encryption, lifecycle, TLS-only policy and optional Object Lock. Used by cloudtrail and config |
| [ecs-task-roles](modules/ecs-task-roles) | Execution and task IAM roles for an ECS task, with secrets access. Used by ecs-fargate |
| [ecs-autoscaling](modules/ecs-autoscaling) | Target tracking autoscaling (CPU and memory) for an ECS service. Used by ecs-fargate |
| [vpc-flow-logs](modules/vpc-flow-logs) | VPC flow logs to CloudWatch Logs with the IAM role. Used by vpc |
| [vpc-endpoints](modules/vpc-endpoints) | Interface and gateway VPC endpoints with endpoint policies |
| [api-gateway-http](modules/api-gateway-http) | API Gateway v2 HTTP API with integrations, routes, and a deployable stage |

Needs Terraform >= 1.5 and AWS provider >= 5.81 (works on 6.x).

## Using a module

Point `source` at this repo and pin a tag:

```hcl
module "vpc" {
  source = "git::https://github.com/KashyapNaksh12/terraform-aws-building-blocks.git//modules/vpc?ref=v1.0.0"

  name            = "prod"
  azs             = ["us-east-1a", "us-east-1b"]
  public_subnets  = ["10.0.0.0/24", "10.0.1.0/24"]
  private_subnets = ["10.0.10.0/24", "10.0.11.0/24"]
}
```

Inputs/outputs for each module are in its README.

The modules don't have provider blocks, so region, default tags, assume role etc. go in your root config.

Policy ARNs, targets and rules are passed as maps rather than lists, so `for_each` keys stay the same even when the values are only known after apply.

## Example

`examples/complete` puts everything together: VPC, ALB in front of two EC2 instances, Postgres, S3, DynamoDB, ECR, a Lambda and optionally a role for GitHub Actions.

```bash
cd examples/complete
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
```

Heads up, this costs money (NAT gateway, RDS, ALB). Destroy it when you're done.

`examples/ecs-cloudfront` runs nginx on Fargate behind an ALB, with CloudFront in front. The ALB only accepts traffic from CloudFront. Set `domain_name` and `route53_zone_id` to get a certificate and DNS record for your own domain.

`examples/soc2-baseline` sets up the account-level controls for a SOC2 audit: CloudTrail with security alarms, Config with rules, GuardDuty, Security Hub, Inspector, AWS Backup and the account baseline, all alerting to one encrypted SNS topic. See its [README](examples/soc2-baseline/README.md) for how it maps to the trust services criteria.

## Dev

```bash
terraform fmt -recursive
terraform -chdir=modules/ssm-parameters init -backend=false
terraform -chdir=modules/ssm-parameters test
pre-commit install
```

CI discovers and validates every module and example, runs plan-only mocked-provider Terraform tests where present, checks formatting and TFLint, and scans Terraform with Trivy and Checkov. It caches provider plugins and caps validation concurrency to avoid repeatedly downloading the AWS provider and hitting registry rate limits. Actionlint checks workflow syntax. Terraform tests need Terraform 1.7 or newer; reusable modules remain compatible with Terraform >= 1.5. Trivy and Checkov findings are reported without blocking merges until the existing findings are triaged.

To release, tag it and push the tag:

```bash
git tag v1.0.0
git push origin v1.0.0
```
