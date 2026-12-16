module "vpc" {
  source = "./modules/vpc"

  name_prefix = "project"
  environment = "dev"

  tags = {
    Project = "project"
  }
}

module "eks" {
  source = "./modules/eks"

  name_prefix = "project"
  environment = "dev"
  vpc_id      = module.vpc.vpc_id
  subnet_ids  = module.vpc.private_subnet_ids

  tags = {
    Project = "project"
  }
}

module "rds" {
  source = "./modules/rds"

  name_prefix = "project"
  environment = "dev"
  use_aurora  = false

  vpc_id                     = module.vpc.vpc_id
  subnet_ids                 = module.vpc.private_subnet_ids
  allowed_security_group_ids = [module.eks.node_security_group_id]

  engine         = "postgres"
  engine_version = "16.4"
  instance_class = "db.t3.micro"
  multi_az       = false

  db_name         = "appdb"
  master_username = "dbadmin"

  max_connections = "100"
  log_statement   = "ddl"
  work_mem        = "16384"

  tags = {
    Project = "project"
  }
}
