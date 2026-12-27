locals {
  dashboard_body = {
    widgets = [
      {
        type = "metric"
        x = 0
        y = 0
        width = 12
        height = 6
        properties = {
          title = "Application Load Balancer request and error metrics"
          view = "timeSeries"
          region = data.aws_region.current.name
          metrics = var.alb_arn_suffix == null ? [] : [
            ["AWS/ApplicationELB", "RequestCount", "LoadBalancer", var.alb_arn_suffix],
            [".", "HTTPCode_ELB_5XX_Count", ".", "."],
            [".", "HTTPCode_Target_5XX_Count", ".", "."]
          ]
          period = 300
          stat = "Sum"
        }
      },
      {
        type = "metric"
        x = 12
        y = 0
        width = 12
        height = 6
        properties = {
          title = "RDS CPU and database connections"
          view = "timeSeries"
          region = data.aws_region.current.name
          metrics = var.rds_identifier == null ? [] : [
            ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", var.rds_identifier],
            [".", "DatabaseConnections", ".", "."]
          ]
          period = 300
          stat = "Average"
        }
      }
    ]
  }
}

data "aws_region" "current" {}
