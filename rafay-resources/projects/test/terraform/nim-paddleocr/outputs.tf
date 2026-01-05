output "nim_paddleocr_release_name" {
  description = "Name of the Helm release for NIM PaddleOCR."
  value       = helm_release.nim_paddleocr.name
}

output "nim_paddleocr_namespace" {
  description = "Kubernetes namespace where NIM PaddleOCR is deployed."
  value       = var.kubernetes_namespace
}

output "nim_paddleocr_service_name" {
  description = "Likely name of the NIM PaddleOCR service (usually same as release name)."
  value       = helm_release.nim_paddleocr.name
}

output "nim_ocr_service" {
  description = "Name of the NIM service (thường là tên release)."
  value       = helm_release.nim_paddleocr.name # Hoặc bạn có thể trích xuất từ service resource nếu biết tên chính xác
}

output "app_url" {
  description = "The dynamically generated hostname for the Ingress (using random_string)."
  value       = "${var.service_prefix}-${random_string.suffix_string.result}.${var.base_domain}"
}

output "api_url" {
  description = "The dynamically generated hostname for the Ingress (using random_string)."
  value       = "api-${random_string.suffix_string.result}.${var.base_domain}"
}