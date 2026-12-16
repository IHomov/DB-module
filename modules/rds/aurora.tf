resource "aws_rds_cluster" "this" {
  count = var.use_aurora ? 1 : 0

  cluster_identifier = "${var.name_prefix}-${var.environment}-aurora"

  engine         = local.aurora_engine
  engine_version = local.effective_engine_version

  database_name   = var.db_name
  master_username = var.master_username
  master_password = local.effective_password
  port            = local.effective_port

  db_subnet_group_name            = aws_db_subnet_group.this.name
  vpc_security_group_ids          = [aws_security_group.this.id]
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.aurora[0].name

  storage_encrypted         = true
  backup_retention_period   = var.backup_retention_period
  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = var.skip_final_snapshot ? null : "${var.name_prefix}-${var.environment}-aurora-final-snap"
  deletion_protection       = var.deletion_protection

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-${var.environment}-aurora"
  })
}

# Обов'язковий writer-інстанс при use_aurora = true
resource "aws_rds_cluster_instance" "writer" {
  count = var.use_aurora ? 1 : 0

  identifier         = "${var.name_prefix}-${var.environment}-aurora-writer"
  cluster_identifier = aws_rds_cluster.this[0].id
  engine             = aws_rds_cluster.this[0].engine
  engine_version     = aws_rds_cluster.this[0].engine_version
  instance_class     = local.effective_instance_class

  db_subnet_group_name = aws_db_subnet_group.this.name
  publicly_accessible  = var.publicly_accessible

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-${var.environment}-aurora-writer"
    Role = "writer"
  })
}

# Додаткові reader-інстанси за потреби
resource "aws_rds_cluster_instance" "readers" {
  count = var.use_aurora ? var.aurora_reader_count : 0

  identifier         = "${var.name_prefix}-${var.environment}-aurora-reader-${count.index + 1}"
  cluster_identifier = aws_rds_cluster.this[0].id
  engine             = aws_rds_cluster.this[0].engine
  engine_version     = aws_rds_cluster.this[0].engine_version
  instance_class     = local.effective_instance_class

  db_subnet_group_name = aws_db_subnet_group.this.name
  publicly_accessible  = var.publicly_accessible

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-${var.environment}-aurora-reader-${count.index + 1}"
    Role = "reader"
  })
}