variable "name_prefix" {
  type        = string
  description = "Префікс назв для ресурсів бази даних (наприклад, prod-app)"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,20}$", var.name_prefix))
    error_message = "name_prefix має починатися з малої літери та містити лише малі літери, цифри і дефіс."
  }
}

variable "environment" {
  type        = string
  description = "Назва середовища (dev, stage, prod)"
  default     = "dev"
}

variable "use_aurora" {
  type        = bool
  description = "Якщо true — створюється Aurora Cluster + writer інстанс; якщо false — звичайний aws_db_instance"
  default     = false
}

variable "vpc_id" {
  type        = string
  description = "ID VPC, у якій створюється Security Group для бази даних"
}

variable "subnet_ids" {
  type        = list(string)
  description = "Список ID приватних підмереж (мінімум 2 у різних AZ) для DB Subnet Group"
}

variable "allowed_cidr_blocks" {
  type        = list(string)
  description = "Список CIDR-блоків (наприклад, підмереж VPC/EKS), яким дозволено вхідний трафік на порт БД"
  default     = []
}

variable "allowed_security_group_ids" {
  type        = list(string)
  description = "Список ID Security Groups (наприклад, security group воркерів EKS), яким дозволено доступ до БД"
  default     = []
}

variable "engine" {
  type        = string
  description = "Рушій бази даних: postgres або mysql (та aurora-postgresql / aurora-mysql при потребі)"
  default     = "postgres"
}

variable "engine_version" {
  type        = string
  description = "Версія рушія бази даних (якщо null — підбирається відповідна дефолтна під engine і use_aurora)"
  default     = null
}

variable "instance_class" {
  type        = string
  description = "Клас інстансу БД (для RDS, наприклад db.t3.micro; для Aurora — db.r6g.large або db.t3.medium)"
  default     = null
}

variable "allocated_storage" {
  type        = number
  description = "Початковий обсяг диска в ГБ для звичайного RDS (aws_db_instance)"
  default     = 20
}

variable "max_allocated_storage" {
  type        = number
  description = "Максимальний обсяг диска в ГБ для autoscaling у звичайному RDS (0 вимикає autoscaling)"
  default     = 100
}

variable "db_name" {
  type        = string
  description = "Назва початкової бази даних"
  default     = "appdb"
}

variable "master_username" {
  type        = string
  description = "Ім'я головного користувача БД"
  default     = "dbadmin"
}

variable "master_password" {
  type        = string
  description = "Пароль головного користувача БД (якщо не задано, генерується автоматично через random_password)"
  default     = null
  sensitive   = true
}

variable "port" {
  type        = number
  description = "Порт БД (якщо null — 5432 для PostgreSQL, 3306 для MySQL)"
  default     = null
}

variable "multi_az" {
  type        = bool
  description = "Увімкнути Multi-AZ реплікацію (для RDS — standby-інстанс; для Aurora — додатковий reader за потреби)"
  default     = false
}

variable "aurora_reader_count" {
  type        = number
  description = "Кількість додаткових reader-інстансів у кластері Aurora при use_aurora = true (writer створюється завжди)"
  default     = 0
}

variable "backup_retention_period" {
  type        = number
  description = "Кількість днів зберігання автоматичних бекапів"
  default     = 7
}

variable "skip_final_snapshot" {
  type        = bool
  description = "Чи пропускати фінальний snapshot при видаленні ресурсу"
  default     = true
}

variable "deletion_protection" {
  type        = bool
  description = "Захист від випадкового видалення БД"
  default     = false
}

variable "publicly_accessible" {
  type        = bool
  description = "Чи має інстанс бути доступним ззовні (для продакшну завжди false)"
  default     = false
}

variable "parameter_group_family" {
  type        = string
  description = "Family для Parameter Group (якщо null — визначається автоматично за engine і engine_version)"
  default     = null
}

variable "max_connections" {
  type        = string
  description = "Параметр max_connections у Parameter Group"
  default     = "100"
}

variable "log_statement" {
  type        = string
  description = "Параметр log_statement у Parameter Group (none, ddl, mod, all — для PostgreSQL)"
  default     = "ddl"
}

variable "work_mem" {
  type        = string
  description = "Параметр work_mem у Parameter Group у кілобайтах (наприклад, 16384 = 16MB)"
  default     = "16384"
}

variable "tags" {
  type        = map(string)
  description = "Додаткові теги для всіх ресурсів модуля"
  default     = {}
}