locals {
  is_postgres = contains(["postgres", "aurora-postgresql"], var.engine)
  is_mysql    = contains(["mysql", "aurora-mysql"], var.engine)

  effective_port = var.port != null ? var.port : (local.is_mysql ? 3306 : 5432)

  # Підбираємо коректний engine для RDS та Aurora, якщо користувач передав "postgres" або "mysql"
  rds_engine    = var.engine == "aurora-postgresql" ? "postgres" : (var.engine == "aurora-mysql" ? "mysql" : var.engine)
  aurora_engine = var.engine == "postgres" ? "aurora-postgresql" : (var.engine == "mysql" ? "aurora-mysql" : var.engine)

  # Дефолтні версії рушіїв (можна перевизначити через змінну engine_version)
  default_rds_version    = local.is_mysql ? "8.0" : "16.4"
  default_aurora_version = local.is_mysql ? "8.0.mysql_aurora.3.05.2" : "16.4"

  effective_engine_version = var.engine_version != null ? var.engine_version : (
    var.use_aurora ? local.default_aurora_version : local.default_rds_version
  )

  # Дефолтні класи інстансів
  effective_instance_class = var.instance_class != null ? var.instance_class : (
    var.use_aurora ? "db.r6g.large" : "db.t3.micro"
  )

  # Визначення family для Parameter Group
  pg_major_version = split(".", local.effective_engine_version)[0]
  effective_pg_family = var.parameter_group_family != null ? var.parameter_group_family : (
    var.use_aurora
    ? (local.is_mysql ? "aurora-mysql8.0" : "aurora-postgresql${local.pg_major_version}")
    : (local.is_mysql ? "mysql8.0" : "postgres${local.pg_major_version}")
  )

  common_tags = merge(
    {
      Name        = "${var.name_prefix}-${var.environment}-db"
      Environment = var.environment
      ManagedBy   = "Terraform"
      Module      = "rds"
    },
    var.tags
  )
}

resource "random_password" "master" {
  count   = var.master_password == null ? 1 : 0
  length  = 24
  special = false
}

locals {
  effective_password = var.master_password != null ? var.master_password : random_password.master[0].result
}

resource "aws_db_subnet_group" "this" {
  name       = "${var.name_prefix}-${var.environment}-db-subnets"
  subnet_ids = var.subnet_ids

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-${var.environment}-db-subnets"
  })
}

resource "aws_security_group" "this" {
  name        = "${var.name_prefix}-${var.environment}-db-sg"
  description = "Security group for ${var.name_prefix} (${var.environment}) database"
  vpc_id      = var.vpc_id

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-${var.environment}-db-sg"
  })
}

resource "aws_vpc_security_group_ingress_rule" "cidr" {
  for_each = toset(var.allowed_cidr_blocks)

  security_group_id = aws_security_group.this.id
  description       = "Allow DB access from CIDR ${each.value}"
  cidr_ipv4         = each.value
  from_port         = local.effective_port
  to_port           = local.effective_port
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "security_group" {
  for_each = toset(var.allowed_security_group_ids)

  security_group_id            = aws_security_group.this.id
  description                  = "Allow DB access from SG ${each.value}"
  referenced_security_group_id = each.value
  from_port                    = local.effective_port
  to_port                      = local.effective_port
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "all_outbound" {
  security_group_id = aws_security_group.this.id
  description       = "Allow all outbound traffic"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# Parameter Group для звичайного RDS (коли use_aurora = false)
resource "aws_db_parameter_group" "rds" {
  count = var.use_aurora ? 0 : 1

  name   = "${var.name_prefix}-${var.environment}-pg"
  family = local.effective_pg_family

  dynamic "parameter" {
    for_each = local.is_postgres ? [
      { name = "max_connections", value = var.max_connections },
      { name = "log_statement", value = var.log_statement },
      { name = "work_mem", value = var.work_mem }
    ] : []

    content {
      name  = parameter.value.name
      value = parameter.value.value
    }
  }

  dynamic "parameter" {
    for_each = local.is_mysql ? [
      { name = "max_connections", value = var.max_connections }
    ] : []

    content {
      name  = parameter.value.name
      value = parameter.value.value
    }
  }

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-${var.environment}-pg"
  })

  lifecycle {
    create_before_destroy = true
  }
}

# Cluster Parameter Group для Aurora (коли use_aurora = true)
resource "aws_rds_cluster_parameter_group" "aurora" {
  count = var.use_aurora ? 1 : 0

  name   = "${var.name_prefix}-${var.environment}-aurora-pg"
  family = local.effective_pg_family

  dynamic "parameter" {
    for_each = local.is_postgres ? [
      { name = "max_connections", value = var.max_connections },
      { name = "log_statement", value = var.log_statement },
      { name = "work_mem", value = var.work_mem }
    ] : []

    content {
      name  = parameter.value.name
      value = parameter.value.value
    }
  }

  dynamic "parameter" {
    for_each = local.is_mysql ? [
      { name = "max_connections", value = var.max_connections }
    ] : []

    content {
      name  = parameter.value.name
      value = parameter.value.value
    }
  }

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-${var.environment}-aurora-pg"
  })

  lifecycle {
    create_before_destroy = true
  }
}