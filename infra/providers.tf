provider "aws" {
  region  = "eu-west-1"
  profile = "trendo"

  default_tags {
    tags = {
      Project     = "trendo"
      ManagedBy   = "terraform"
      Environment = "prod"
    }
  }
}
