data "terraform_remote_state" "dev" {
  backend = "s3"
  config = {
    bucket = "stephs-terraform-state"
    key    = "environments/dev/terraform.tfstate"
    region = "us-east-2"
  }
}

output "dev_environment" {
  value       = data.terraform_remote_state.dev.outputs.environment
  description = "Environment name read from dev state file"
}