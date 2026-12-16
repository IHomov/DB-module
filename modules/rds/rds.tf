resource "aws_db_instance" "this" {
  count = var.use_aurora ? 0 : 1

  identifier = "${var.name_prefix}-${var.environment}-rds"

  engine         = local.rds_engine
  engine_version = local.effective_engine_version
  instance_class = local.effective_instance_class

  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage > 0 ? var.max_allocated_storage : null
  storage_encrypted     = true

  db_name  = var.db_name
  username = var.master_username
  password = local.effective_password
  port     = local.effective_port

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.this.id]
  parameter_group_name   = aws_db_parameter_group.rds[0].name

  multi_az            = var.multi_az
  publicly_accessible = var.publicly_accessible

  backup_retention_period   = var.backup_retention_period
  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = var.skip_final_snapshot ? null : "${var.name_prefix}-${var.environment}-rds-final-snap"
  deletion_protection       = var.deletion_protection

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-${var.environment}-rds"
  })
}