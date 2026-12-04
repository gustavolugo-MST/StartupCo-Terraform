
# Define a variable for the region
variable "aws_region" {
  description = "The AWS region where resources will be deployed"
  type        = string
  default     = "us-west-1" # Optional fallback
}
