# Модуль `rds`

Універсальний Terraform-модуль для розгортання баз даних в AWS:
- **Звичайний RDS інстанс** (`aws_db_instance`) при `use_aurora = false` (PostgreSQL або MySQL).
- **Aurora кластер + writer інстанс** (`aws_rds_cluster` + `aws_rds_cluster_instance`) при `use_aurora = true`.

Разом із базою даних модуль автоматично створює:
- `aws_db_subnet_group` у переданих підмережах;
- `aws_security_group` із правилами доступу за CIDR або Security Groups;
- Parameter Group (`aws_db_parameter_group` або `aws_rds_cluster_parameter_group`) з базовими параметрами (`max_connections`, `log_statement`, `work_mem`).

---

## Приклад використання модуля

### Варіант 1: Звичайний RDS (PostgreSQL)

```hcl
module "rds" {
  source = "./modules/rds"

  name_prefix = "django-app"
  environment = "dev"
  use_aurora  = false

  vpc_id                     = module.vpc.vpc_id
  subnet_ids                 = module.vpc.private_subnet_ids
  allowed_security_group_ids = [module.eks.node_security_group_id]

  engine         = "postgres"
  engine_version = "16.4"
  instance_class = "db.t3.micro"
  multi_az       = false

  db_name         = "django_db"
  master_username = "django_admin"

  max_connections = "150"
  log_statement   = "ddl"
  work_mem        = "16384"

  tags = {
    Project = "django-app"
  }
}

```

## Варіант 2: Звичайний RDS (PostgreSQL)


module "rds_aurora" {
  source = "./modules/rds"

  name_prefix = "django-app"
  environment = "prod"
  use_aurora  = true

  vpc_id                     = module.vpc.vpc_id
  subnet_ids                 = module.vpc.private_subnet_ids
  allowed_security_group_ids = [module.eks.node_security_group_id]

  engine              = "postgres"
  engine_version      = "16.4"
  instance_class      = "db.r6g.large"
  aurora_reader_count = 1
  deletion_protection = true
  skip_final_snapshot = false

  tags = {
    Project = "django-app"
  }
}

``

## Як змінити тип БД, engine, клас інстансу та параметри
Перемкнути звичайний RDS ↔ Aurora:
Змініть прапор use_aurora = false на use_aurora = true (або навпаки). У разі потреби також оновіть instance_class (наприклад, з db.t3.micro на db.r6g.large).

## Змінити тип БД (PostgreSQL ↔ MySQL):
Задайте engine = "mysql" (або engine = "postgres"). Порт (3306 або 5432), версія та parameter_group_family підберуться автоматично, якщо не задані явно.

## Змінити версію рушія (engine_version):
Передайте потрібну версію, наприклад engine_version = "16.4" або "8.0". Якщо потрібно, явно вкажіть parameter_group_family (наприклад, "postgres16" або "aurora-postgresql16").

## Змінити клас інстансу (instance_class):
Задайте потрібний тип інстансу, наприклад instance_class = "db.t3.small" або "db.r6i.large".

## Змінити параметри БД:
Використовуйте змінні max_connections, log_statement (none, ddl, mod, all) та work_mem (значення в KB, наприклад "32768" для 32 MB).

## Опис змінних

## Опис змінних

| Змінна | Тип | За замовчуванням | Опис |
| :--- | :--- | :--- | :--- |
| `name_prefix` | `string` | — (обов'язкова) | Префікс імен для ресурсів БД |
| `environment` | `string` | `"dev"` | Середовище розгортання (`dev`, `stage`, `prod`) |
| `use_aurora` | `bool` | `false` | `true` — Aurora кластер + writer, `false` — звичайний RDS інстанс |
| `vpc_id` | `string` | — (обов'язкова) | ID VPC для Security Group |
| `subnet_ids` | `list(string)` | — (обов'язкова) | Список підмереж для DB Subnet Group |
| `allowed_cidr_blocks` | `list(string)` | `[]` | Дозволені CIDR-блоки для вхідного підключення |
| `allowed_security_group_ids` | `list(string)` | `[]` | Дозволені Security Groups для вхідного підключення |
| `engine` | `string` | `"postgres"` | Рушій БД (`postgres`, `mysql`, `aurora-postgresql`, `aurora-mysql`) |
| `engine_version` | `string` | `null` | Версія рушія (якщо `null` — підбирається автоматично) |
| `instance_class` | `string` | `null` | Клас інстансу (за замовчуванням `db.t3.micro` для RDS або `db.r6g.large` для Aurora) |
| `allocated_storage` | `number` | `20` | Початковий обсяг диска (ГБ) для звичайного RDS |
| `max_allocated_storage` | `number` | `100` | Максимальний обсяг диска (ГБ) при autoscaling для RDS |
| `db_name` | `string` | `"appdb"` | Назва бази даних |
| `master_username` | `string` | `"dbadmin"` | Ім'я головного користувача |
| `master_password` | `string` | `null` | Пароль головного користувача (якщо `null` — генерується автоматично) |
| `port` | `number` | `null` | Порт БД (за замовчуванням `5432` для Postgres, `3306` для MySQL) |
| `multi_az` | `bool` | `false` | Multi-AZ режим для звичайного RDS |
| `aurora_reader_count` | `number` | `0` | Кількість додаткових reader-інстансів у кластері Aurora |
| `backup_retention_period` | `number` | `7` | Термін зберігання автоматичних бекапів у днях |
| `skip_final_snapshot` | `bool` | `true` | Чи пропускати фінальний snapshot при видаленні |
| `deletion_protection` | `bool` | `false` | Захист від видалення |
| `publicly_accessible` | `bool` | `false` | Публічний доступ до інстансу |
| `parameter_group_family` | `string` | `null` | Family для Parameter Group (якщо `null` — визначається автоматично) |
| `max_connections` | `string` | `"100"` | Параметр `max_connections` у Parameter Group |
| `log_statement` | `string` | `"ddl"` | Параметр `log_statement` у Parameter Group |
| `work_mem` | `string` | `"16384"` | Параметр `work_mem` (у KB) у Parameter Group |
| `tags` | `map(string)` | `{}` | Додаткові теги для ресурсів |