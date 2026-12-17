output "endpoint" {
  description = "Endpoint для підключення (writer endpoint для Aurora або address для звичайного RDS)"
  value       = var.use_aurora ? try(aws_rds_cluster.this[0].endpoint, null) : try(aws_db_instance.this[0].address, null)
}

output "reader_endpoint" {
  description = "Reader endpoint для Aurora (null для звичайного RDS)"
  value       = var.use_aurora ? try(aws_rds_cluster.this[0].reader_endpoint, null) : null
}

output "port" {
  description = "Порт бази даних"
  value       = local.effective_port
}

output "db_name" {
  description = "Назва створеної бази даних"
  value       = var.db_name
}

output "master_username" {
  description = "Ім'я головного користувача БД"
  value       = var.master_username
}

output "master_password" {
  description = "Пароль головного користувача БД"
  value       = local.effective_password
  sensitive   = true
}

output "security_group_id" {
  description = "ID Security Group бази даних"
  value       = aws_security_group.this.id
}

output "db_subnet_group_name" {
  description = "Назва DB Subnet Group"
  value       = aws_db_subnet_group.this.name
}

output "parameter_group_name" {
  description = "Назва створеної Parameter Group"
  value = var.use_aurora ? (
    try(aws_rds_cluster_parameter_group.aurora[0].name, null)
    ) : (
    try(aws_db_parameter_group.rds[0].name, null)
  )
}
