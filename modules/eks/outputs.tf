output "cluster_name" {
  description = "Назва EKS кластера"
  value       = aws_eks_cluster.this.name
}

output "cluster_endpoint" {
  description = "Endpoint API-сервера EKS кластера"
  value       = aws_eks_cluster.this.endpoint
}

output "node_security_group_id" {
  description = "ID Security Group для worker-нод EKS"
  value       = aws_security_group.nodes.id
}
