locals {
  all_instances = merge(aws_instance.unprotected_instances, aws_instance.protected_instances)
}

output "instance_ids" {
  description = "Map of instance name => instance ID."
  value       = { for name, inst in local.all_instances : name => inst.id }
}

output "private_ips" {
  description = "Map of instance name => private IP address."
  value       = { for name, inst in local.all_instances : name => inst.private_ip }
}
