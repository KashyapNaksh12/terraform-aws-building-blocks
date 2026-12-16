# ssm-parameters

Creates Systems Manager Parameter Store parameters from a map. SecureString parameters use the AWS managed key by default, or a customer managed KMS key supplied per parameter or as a default. Values are stored in Terraform state, so protect the state accordingly.

## Usage

```hcl
module "app_parameters" {
  source = "git::https://github.com/KashyapNaksh12/terraform-aws-building-blocks.git//modules/ssm-parameters?ref=v1.5.0"

  path_prefix       = "/prod/api"
  default_kms_key_id = module.kms.key_arn
  parameters = {
    LOG_LEVEL = { value = "info" }
    DATABASE_URL = {
      value = "postgres://..."
      type  = "SecureString"
    }
  }
}
```

Parameter keys are relative names under `path_prefix`; they remain stable `for_each` keys. The module does not create IAM policies. Grant consumers `ssm:GetParameter` or `ssm:GetParametersByPath` and, for SecureString, `kms:Decrypt` on the key.
