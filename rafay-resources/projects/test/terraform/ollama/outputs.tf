output "ollama_namespace" {
  description = "Namespace cài Ollama"
  value       = var.ollama_namespace
}

output "ollama_service" {
  description = "Tên service để truy cập nội bộ cluster"
  value       = kubernetes_service.ollama.metadata[0].name
}

output "ollama_ingress_url" {
  description = "URL Ingress (nếu bật)"
  value       = var.ollama_enable_ingress ? "http://${var.ollama_ingress_host}" : null
}

output "ollama_nodeport_hint" {
  description = "Gợi ý truy cập nếu dùng NodePort"
  value = var.ollama_enable_ingress || var.ollama_service_type != "NodePort" ? null : "kubectl -n ${var.ollama_namespace} get svc ${kubernetes_service.ollama.metadata[0].name} -o wide"
}
