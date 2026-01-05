variable "namespace_name" {
  description = "Namespace triển khai"
  type        = string
  default     = "qdrant"
}

variable "app_name" {
  description = "Tên app (label/metadata)"
  type        = string
  default     = "qdrant"
}

variable "image_repo" {
  description = "Repo image Qdrant"
  type        = string
  default     = "qdrant/qdrant"
}

variable "image_tag" {
  description = "Tag image Qdrant"
  type        = string
  default     = "latest"
}

variable "replicas" {
  description = "Số replica (đơn node DB ⇒ 1)"
  type        = number
  default     = 1
}

variable "storage_class_name" {
  description = "StorageClass cho PVC (để null dùng default SC)"
  type        = string
  default     = null
}

variable "storage_size" {
  description = "Dung lượng lưu trữ cho Qdrant"
  type        = string
  default     = "50Gi"
}

variable "cpu_request" {
  type    = string
  default = "250m"
}
variable "mem_request" {
  type    = string
  default = "512Mi"
}
variable "cpu_limit" {
  type    = string
  default = "1"
}
variable "mem_limit" {
  type    = string
  default = "2Gi"
}

variable "service_type" {
  description = "Kiểu Service"
  type        = string
  default     = "NodePort"
  validation {
    condition     = contains(["ClusterIP", "NodePort", "LoadBalancer"], var.service_type)
    error_message = "service_type phải là ClusterIP/NodePort/LoadBalancer."
  }
}

variable "http_node_port" {
  description = "NodePort cho HTTP (6333) nếu service_type=NodePort"
  type        = number
  default     = 32508
  validation {
    condition     = var.service_type != "NodePort" || (var.http_node_port >= 30000 && var.http_node_port <= 32767)
    error_message = "http_node_port phải trong 30000-32767 khi dùng NodePort."
  }
}

variable "grpc_node_port" {
  description = "NodePort cho gRPC (6334) nếu service_type=NodePort"
  type        = number
  default     = 32509
  validation {
    condition     = var.service_type != "NodePort" || (var.grpc_node_port >= 30000 && var.grpc_node_port <= 32767)
    error_message = "grpc_node_port phải trong 30000-32767 khi dùng NodePort."
  }
}

variable "enable_ingress" {
  description = "Bật Ingress cho HTTP 6333"
  type        = bool
  default     = false
}

variable "ingress_host" {
  description = "FQDN Ingress (bắt buộc nếu enable_ingress=true)"
  type        = string
  default     = ""
}

variable "ingress_tls_secret_name" {
  description = "Secret TLS (nếu rỗng thì Ingress không bật TLS)"
  type        = string
  default     = ""
}

variable "enable_prometheus_annotations" {
  description = "Thêm annotation Prometheus scrape vào Service HTTP"
  type        = bool
  default     = true
}

variable "config_yaml" {
  description = <<EOT
Nội dung qdrant config.yaml. Nếu rỗng ⇒ dùng mặc định image.
Nếu có nội dung ⇒ sẽ mount vào /qdrant/config/production.yaml
Ví dụ:
service:
  host: 0.0.0.0
  http_port: 6333
  grpc_port: 6334
EOT
  type    = string
  default = ""
}
