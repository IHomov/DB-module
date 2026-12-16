variable "name_prefix" {
  type        = string
  description = "Префікс імен для мережевих ресурсів VPC"
}

variable "environment" {
  type        = string
  description = "Назва середовища (dev, stage, prod)"
  default     = "dev"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR-блок для VPC"
  default     = "10.0.0.0/16"
}

variable "azs" {
  type        = list(string)
  description = "Список Availability Zones (мінімум 2 для RDS/Aurora та EKS)"
  default     = ["eu-central-1a", "eu-central-1b"]
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "CIDR-блоки публічних підмереж"
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "CIDR-блоки приватних підмереж (для RDS та EKS worker nodes)"
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "tags" {
  type        = map(string)
  description = "Додаткові теги для ресурсів VPC"
  default     = {}
}
