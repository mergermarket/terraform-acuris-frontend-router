# required
variable "name" {
  description = "The name of the ALB. This name must be unique within your AWS account, can have a maximum of 32 characters"
  type        = string
}

variable "vpc_id" {
  description = "The id of the VPC that the desired security group belongs to"
  type        = string
}

variable "subnet_ids" {
  description = "A list of subnet IDs to attach to the ALB"
  type        = list(string)
}

variable "certificate_domain_name" {
  description = "Domain name as used in AWS ACM Certificate - this will be used by Terraform Data Source to resolve the actual certificate ARN"
  type        = string
}

variable "default_target_group_arn" {
  description = "The ARN of the default Target Group to which to route traffic"
  type        = string
}

# optional
variable "internal" {
  description = "If true, the ALB will be internal"
  type        = string
  default     = "true"
}

variable "extra_security_groups" {
  description = "Extra security groups to be attached to ALB"
  type        = list(string)
  default     = [""]
}

variable "access_logs_bucket" {
  description = "An S3 bucket to send access logs to"
  default     = ""
}

variable "access_logs_enabled" {
  description = "Whether or not to enable access logs"
  default     = false
}

variable "tags" {
  description = "A map of tags to add to all resources"
  default     = {}
}

variable "idle_timeout" {
  description = "The time in seconds that the connection is allowed to be idle."
  type        = string
  default     = "60"
}

variable "run_data" {
  description = "Used to switch off data resources when unit testing"
  default     = true
}

variable "preserve_host_header" {
  description = "Whether to preserve the host header when routing to the target group"
  type        = string
  default     = "false"
}

variable "ssl_policy" {
  description = "The name of the SSL (security) policy for the HTTPS listener, which determines the TLS protocols and ciphers the ALB will negotiate. Defaults to the AWS provider default"
  type        = string
  default     = "ELBSecurityPolicy-2016-08"
}

variable "cloudfront_origin_ingress" {
  description = "Allow the AWS-managed CloudFront origin-facing prefix list to reach the ALB on tcp/443, via a separate security group attached to the ALB. When true and ingress_prefix_list_ids is empty, the default security group is no longer open to 0.0.0.0/0"
  type        = bool
  default     = false
}

variable "ingress_prefix_list_ids" {
  description = "A list of customer managed prefix list IDs allowed to access the ALB on ports 80 and 443. If empty, the ALB is open to 0.0.0.0/0 on those ports"
  type        = list(string)
  default     = []
}
