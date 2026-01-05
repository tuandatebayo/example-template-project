variable "namespace_name" {
  type        = string
  default     = "doc-research"
  description = "Namespace để triển khai"
}

variable "app_name" {
  type        = string
  default     = "document-research-assistant"
}

variable "image_repo" {
  type        = string
  default     = "tuandatebayo/doc-research"
}

variable "image_tag" {
  type        = string
  default     = "latest"
}

variable "replicas" {
  type        = number
  default     = 1
}

variable "container_port" {
  type        = number
  default     = 8501
}

variable "service_type" {
  type        = string
  default     = "NodePort"
  validation {
    condition     = contains(["ClusterIP", "NodePort", "LoadBalancer"], var.service_type)
    error_message = "service_type phải là ClusterIP, NodePort hoặc LoadBalancer."
  }
}

variable "qdrant_host" {
  type        = string
  default     = "http://qdrant-svc.qdrant.svc.cluster.local"
}

variable "qdrant_port" {
  type        = number
  default     = 6333
}

variable "ollama_base_url" {
  type        = string
  default     = "http://ollama.ollama.svc.cluster.local:11434"
}

variable "cpu_request" {
  type        = string
  default     = "2"
}

variable "mem_request" {
  type        = string
  default     = "4Gi"
}

variable "cpu_limit" {
  type        = string
  default     = "4"
}

variable "mem_limit" {
  type        = string
  default     = "8Gi"
}

# Bật Ingress nếu cần (tuỳ chọn)
variable "enable_ingress" {
  type        = bool
  default     = false
}

variable "ingress_host" {
  type        = string
  default     = ""
  description = "FQDN cho Ingress (bắt buộc nếu enable_ingress=true)"
}

variable "ingress_tls_secret_name" {
  type        = string
  default     = ""
  description = "Tên secret TLS (nếu để trống thì Ingress không bật TLS)"
}
