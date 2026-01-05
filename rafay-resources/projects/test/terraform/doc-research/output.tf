output "namespace" {
  value = kubernetes_namespace_v1.ns.metadata[0].name
}

output "deployment_name" {
  value = kubernetes_deployment_v1.app.metadata[0].name
}

output "service_name" {
  value = kubernetes_service_v1.svc.metadata[0].name
}

output "service_type" {
  value = kubernetes_service_v1.svc.spec[0].type
}

output "service_cluster_ip" {
  value = kubernetes_service_v1.svc.spec[0].cluster_ip
}

# Nếu Service là NodePort, in ra node_port được K8s cấp
output "service_node_port" {
  value       = try(kubernetes_service_v1.svc.spec[0].port[0].node_port, null)
  description = "NodePort (nếu service_type=NodePort)"
}

# URL gợi ý (nếu dùng Ingress)
output "ingress_host" {
  value       = var.enable_ingress ? var.ingress_host : null
  description = "Host Ingress (nếu bật Ingress)"
}
