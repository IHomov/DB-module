output "rds_endpoint" {
  description = "Endpoint бази даних (writer endpoint для Aurora або address для RDS)"
  value       = module.rds.endpoint
}

output "rds_port" {
  description = "Порт підключення до бази даних"
  value       = module.rds.port
}

output "rds_security_group_id" {
  description = "ID Security Group бази даних"
  value       = module.rds.security_group_id
}