terraform {
  backend "s3" {
    bucket       = "trendo-tf-state-537359336804"
    key          = "trendo/terraform.tfstate"
    region       = "eu-west-1"
    profile      = "trendo"
    encrypt      = true
    use_lockfile = true
  }
}
