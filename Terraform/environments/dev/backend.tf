terraform {
     backend "s3" {
     bucket       = "terraform-state-bucket"
     key          = "employee-portal/dev/terraform.tfstate"
     region       = "ap-south-1"
     encrypt      = true
     use_lockfile = true
   }
}