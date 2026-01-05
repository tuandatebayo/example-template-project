variable "ollama_namespace" {
  description = "Namespace cài Ollama"
  type        = string
  default     = "ollama"
}

variable "ollama_image" {
  description = "Image Ollama"
  type        = string
  default     = "ollama/ollama:latest"
}

variable "ollama_storage_size" {
  description = "Dung lượng lưu model (PVC)"
  type        = string
  default     = "50Gi"
}

variable "ollama_storage_class" {
  type        = string
  description = "Tên StorageClass dùng cho PVC"
  default     = "local-path"
}

variable "ollama_replicas" {
  description = "Số replica cho Ollama (thường 1)"
  type        = number
  default     = 1
}

variable "ollama_enable_ingress" {
  description = "Bật Ingress cho Ollama"
  type        = bool
  default     = false
}

variable "ollama_ingress_host" {
  description = "Host truy cập Ingress (nếu bật)"
  type        = string
  default     = "ollama.example.com"
}

variable "ollama_service_type" {
  description = "Kiểu Service (ClusterIP/NodePort)"
  type        = string
  default     = "NodePort"
}

variable "ollama_node_port" {
  description = "NodePort thủ công (khi service_type = NodePort, để 0 nếu để K8s tự cấp)"
  type        = number
  default     = 0
}

variable "ollama_cpu_request" {
  description = "CPU request"
  type        = string
  default     = "500m"
}

variable "ollama_cpu_limit" {
  description = "CPU limit"
  type        = string
  default     = "2"
}

variable "ollama_mem_request" {
  description = "Memory request"
  type        = string
  default     = "1Gi"
}

variable "ollama_mem_limit" {
  description = "Memory limit"
  type        = string
  default     = "8Gi"
}

variable "ollama_gpu_count" {
  description = "Số GPU cấp phát cho Pod (0 nếu không dùng GPU)"
  type        = number
  default     = 1
}

# variable "ollama_node_selector" {
#   description = "Node selector (ví dụ: { \"kubernetes.io/hostname\" = \"gpu-node-1\" })"
#   type        = map(string)
#   default     = {}
# }

# variable "ollama_tolerations" {
#   description = "Tolerations cho pod (ví dụ để vào node GPU)"
#   type = list(object({
#     key      = string
#     operator = string
#     value    = string
#     effect   = string
#   }))
#   default = []
# }

variable "ollama_annotations" {
  description = "Annotations cho Service/Ingress nếu cần"
  type        = map(string)
  default     = {}
}

variable "http_proxy"  { 
  type = string
  default = "http://10.200.1.55:3128" 
  }
variable "https_proxy" { 
  type = string
  default = "http://10.200.1.55:3128" 
} # để trống sẽ fallback sang http_proxy
variable "no_proxy"    {
  type    = string
  default = "127.0.0.1,localhost,::1,.svc,.cluster.local,kubernetes.default.svc,10.0.0.0/8,*.svc.cluster.local,cluster.local"
}
