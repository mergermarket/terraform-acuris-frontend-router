output "alb_dns_name" {
  value = module.alb.alb_dns_name
}

output "alb_listener_arn" {
  value = module.alb.alb_listener_arn
}

output "default_target_group_arn" {
  value = aws_alb_target_group.default_target_group.arn
}

output "dns_record_fqdn" {
  value = var.create_dns_record ? module.dns_record[0].fqdn : null
}