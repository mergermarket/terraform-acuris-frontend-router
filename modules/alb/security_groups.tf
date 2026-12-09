locals {
  # The default SG is open to the world unless access is restricted, either to managed prefix lists
  # (ingress_prefix_list_ids) or to CloudFront only (cloudfront_origin_ingress).
  ingress_cidr_blocks = (length(var.ingress_prefix_list_ids) == 0 && !var.cloudfront_origin_ingress) ? ["0.0.0.0/0"] : []

  # With only cloudfront_origin_ingress set, the default SG has no ingress at all: CloudFront reaches the
  # ALB through the separate SG below. In every other case it keeps its tcp/80 + tcp/443 rules.
  default_ingress_ports = (length(var.ingress_prefix_list_ids) > 0 || !var.cloudfront_origin_ingress) ? [80, 443] : []
}

resource "aws_security_group" "default" {
  vpc_id = var.vpc_id

  dynamic "ingress" {
    for_each = local.default_ingress_ports

    content {
      from_port       = ingress.value
      to_port         = ingress.value
      protocol        = "tcp"
      cidr_blocks     = local.ingress_cidr_blocks
      prefix_list_ids = var.ingress_prefix_list_ids
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# CloudFront origin-facing IPs (AWS-managed prefix list). The list counts as ~55 rules per port against the
# security group rule quota (default 60), so it lives in its own SG rather than alongside the Akamai list in
# the default SG, and only on tcp/443: CloudFront reaches these origins https-only.
data "aws_ec2_managed_prefix_list" "cloudfront" {
  count = var.cloudfront_origin_ingress ? 1 : 0
  name  = "com.amazonaws.global.cloudfront.origin-facing"
}

resource "aws_security_group" "cloudfront" {
  count = var.cloudfront_origin_ingress ? 1 : 0

  name_prefix = "terraform-cloudfront-"
  description = "Allow CloudFront origin-facing IPs to the ALB on tcp/443"
  vpc_id      = var.vpc_id
  tags        = var.tags

  ingress {
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    prefix_list_ids = [data.aws_ec2_managed_prefix_list.cloudfront[0].id]
  }

  lifecycle {
    create_before_destroy = true
  }
}
