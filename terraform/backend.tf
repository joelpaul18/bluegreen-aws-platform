terraform {
  backend "s3" {
    bucket       = "joel-terraform-state-storage"
    key          = "project/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}