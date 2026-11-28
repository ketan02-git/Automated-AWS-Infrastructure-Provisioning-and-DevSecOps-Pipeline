
terraform {
  # Configure the S3 backend after creating the
  # remote state bucket separately.

  # backend "s3" {
  #   bucket       = "your-unique-terraform-state-bucket"
  #   key          = "employee-portal/dev/terraform.tfstate"
  #   region       = "ap-south-1"
  #   encrypt      = true
  #   use_lockfile = true
  # }
}
