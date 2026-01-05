output "jupyterhub_namespace" {
  value = var.namespace
}

output "jupyterhub_ingress_url" {
  description = "URL truy cập khi bật Ingress"
  value       = var.enable_ingress ? "http://${var.ingress_host}" : null
}

output "jupyterhub_nodeport_hint" {
  description = "Gợi ý cách truy cập nếu dùng NodePort"
  value       = var.enable_ingress ? null : "kubectl -n ${var.namespace} get svc proxy-public -o wide"
}
