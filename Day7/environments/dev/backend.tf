terraform {
  backend "s3" {
    bucket         = "stephs-terraform-state"
    key            = "environments/dev/terraform.tfstate"
    region         = "us-east-2"
    dynamodb_table = "terraform-state-locks"
    encrypt        = true
  }
}