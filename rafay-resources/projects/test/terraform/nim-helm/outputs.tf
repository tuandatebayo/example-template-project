output "nim_release_name" {
  description = "Name of the Helm release for NIM."
  value       = helm_release.nim_llm.name
}

output "nim_namespace" {
  description = "Kubernetes namespace where NIM is deployed."
  value       = var.kubernetes_namespace
}

output "nim_service_name" {
  description = "Name of the NIM service (thường là tên release)."
  value       = helm_release.nim_llm.name # Hoặc bạn có thể trích xuất từ service resource nếu biết tên chính xác
}

output "nim_service" {
  description = "Name of the NIM service (thường là tên release)."
  value       = helm_release.nim_llm.name # Hoặc bạn có thể trích xuất từ service resource nếu biết tên chính xác
}

output "app_url" {
  description = "The dynamically generated hostname for the Ingress (using random_string)."
  value       = "${var.service_prefix}-${random_string.suffix_string.result}.${var.base_domain}"
}

output "api_url" {
  description = "The dynamically generated hostname for the Ingress (using random_string)."
  value       = "api-${random_string.suffix_string.result}.${var.base_domain}"
}