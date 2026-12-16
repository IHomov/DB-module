variable "name_prefix" {
  type        = string
  description = "Префікс імен для кластера EKS та супутніх ресурсів"
}

variable "environment" {
  type        = string
  description = "Назва середовища (dev, stage, prod)"
  default     = "dev"
}

variable "kubernetes_version" {
  type        = string
  description = "Версія Kubernetes для EKS кластера"
  default     = "1.31"
}

variable "vpc_id" {
  type        = string
  description = "ID VPC, де розгортається EKS"
}

variable "subnet_ids" {
  type        = list(string)
  description = "Список ID підмереж для EKS кластера та node group"
}

variable "node_instance_types" {
  type        = list(string)
  description = "Типи EC2-інстансів для керованої node group"
  default     = ["t3.medium"]
}

variable "node_desired_size" {
  type        = number
  description = "Бажана кількість worker-нод"
  default     = 1
}

variable "node_min_size" {
  type        = number
  description = "Мінімальна кількість worker-нод"
  default     = 1
}

variable "node_max_size" {
  type        = number
  description = "Максимальна кількість worker-нод"
  default     = 2
}

variable "enable_ebs_csi_driver" {
  type        = bool
  description = "Чи встановлювати аддон AWS EBS CSI Driver"
  default     = true
}

variable "tags" {
  type        = map(string)
  description = "Додаткові теги для ресурсів EKS"
  default     = {}
}
