output "namespace" {
  value = kubernetes_namespace_v1.ns.metadata[0].name
}

output "statefulset_name" {
  value = kubernetes_stateful_set_v1.qdrant.metadata[0].name
}

output "service_name" {
  value = kubernetes_service_v1.svc.metadata[0].name
}

output "service_type" {
  value = kubernetes_service_v1.svc.spec[0].type
}

output "cluster_ip" {
  value = kubernetes_service_v1.svc.spec[0].cluster_ip
}

output "http_node_port" {
  value       = try(kubernetes_service_v1.svc.spec[0].port[0].node_port, null)
  description = "NodePort HTTP (nếu dùng NodePort)"
}

output "grpc_node_port" {
  value       = try(kubernetes_service_v1.svc.spec[0].port[1].node_port, null)
  description = "NodePort gRPC (nếu dùng NodePort)"
}

output "ingress_host" {
  value       = var.enable_ingress ? var.ingress_host : null
  description = "FQDN Ingress (nếu bật)"
}
