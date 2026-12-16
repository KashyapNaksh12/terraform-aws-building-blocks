# cloudwatch-dashboard

Creates a CloudWatch dashboard from a map of metric widgets. Widget definitions are sorted by their map keys for stable plans and JSON output. Widget `properties` use the CloudWatch dashboard body schema.

## Usage

```hcl
module "service_dashboard" {
  source = "git::https://github.com/KashyapNaksh12/terraform-aws-building-blocks.git//modules/cloudwatch-dashboard?ref=v1.5.0"

  name = "prod-service"
  widgets = {
    requests = {
      x = 0, y = 0, width = 12, height = 6
      properties = {
        title  = "Requests"
        region = "us-east-1"
        metrics = [["AWS/ApplicationELB", "RequestCount", "LoadBalancer", "app/prod/abc"]]
        period = 300
        stat   = "Sum"
      }
    }
  }
}
```

The module supports metric widgets; dashboard body details such as region, metrics, and annotations belong in each widget's `properties` map.
