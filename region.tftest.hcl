mock_provider "aws" {
  mock_data "aws_region" {
    defaults = {
      # Distinct values catch accidental use of the deprecated name on v6.
      region = "us-west-2"
      name   = "us-east-1"
    }
  }
}

variables {
  log_group_name    = "test"
  metrics           = {}
  kms_master_key_id = "alias/aws/sns"
  sns_topic_arn     = "arn:aws:sns:us-west-2:123456789012:alerts"
}

run "use_provider_region" {
  command = plan

  assert {
    condition = can(regex(
      contains(keys(data.aws_region.current), "region") ? "region=us-west-2#" : "region=us-east-1#",
      output.dashboard_combined
    ))
    error_message = "The dashboard URL should default to the current AWS region."
  }
}

run "prefer_explicit_region" {
  command = plan

  variables {
    log_group_region = "eu-west-1"
  }

  assert {
    condition     = can(regex("region=eu-west-1#", output.dashboard_individual))
    error_message = "The explicit log group region should override the provider region."
  }
}
