variable "project" {
  description = "Name used for resource names and tags."
  type        = string
  default     = "autoserver"
}

variable "region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "eu-central-1"
}

variable "aws_profile" {
  description = "AWS CLI profile to use (aws configure --profile ...). Null uses the default credential chain."
  type        = string
  default     = null
}

variable "admin_cidr" {
  description = "CIDR allowed to reach SSH on both servers, e.g. your public IP as 203.0.113.10/32."
  type        = string

  validation {
    condition     = can(cidrhost(var.admin_cidr, 0)) && var.admin_cidr != "0.0.0.0/0"
    error_message = "admin_cidr must be a valid CIDR and must not be 0.0.0.0/0."
  }
}

variable "public_key_path" {
  description = "Path to the SSH public key Ansible will use to log in."
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "instance_type" {
  description = "EC2 instance type for both servers."
  type        = string
  default     = "t3.micro"
}

variable "data_volume_size" {
  description = "Size in GiB of the encrypted data volume attached to the database server."
  type        = number
  default     = 20
}

variable "log_retention_days" {
  description = "CloudWatch Logs retention for the application log group."
  type        = number
  default     = 30
}

variable "enable_guardduty" {
  description = "Create a GuardDuty detector. Set false if the account already has one in this region."
  type        = bool
  default     = true
}

variable "enable_aws_config" {
  description = "Create an AWS Config recorder and the encrypted-volumes rule. Set false if the account already has a recorder in this region."
  type        = bool
  default     = true
}
