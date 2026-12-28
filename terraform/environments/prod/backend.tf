terraform {
  backend "s3" {
    # Configure bucket, key, and region in backend.hcl before terraform init.
    # Native S3 lockfile is enabled through use_lockfile=true in that file.
  }
}
