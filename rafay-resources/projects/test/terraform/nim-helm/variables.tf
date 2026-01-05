variable "ngc_api_key" {
  description = "Your NVIDIA NGC API Key."
  type        = string
  sensitive   = true # Quan trọng: Đánh dấu là sensitive để không lộ ra trong logs
}

variable "kubernetes_namespace" {
  description = "Kubernetes namespace to deploy NIM into."
  type        = string
  default     = "nim"
}

variable "create_namespace" {
  description = "Whether to create the Kubernetes namespace if it doesn't exist."
  type        = bool
  default     = true
}

variable "nim_release_name" {
  description = "Helm release name for NIM."
  type        = string
  default     = "llama32"
}

# --- Biến cho custom-values.yaml ---
variable "nim_image_repository" {
  description = "NIM container image repository."
  type        = string
  default     = "nvcr.io/nim/meta/llama-3.2-1b-instruct"
}

variable "nim_image_tag" {
  description = "NIM container image tag."
  type        = string
  default     = "1.8.5" # Nên giữ tag này đồng bộ với chart version hoặc kiểm tra tương thích
}

variable "nim_chart_version" {
  description = "Version of the NIM LLM Helm chart to deploy."
  type        = string
  default     = "1.7.0" # Cần khớp với phiên bản chart bạn muốn dùng
}

variable "nim_persistence_enabled" {
  description = "Enable persistence for model storage."
  type        = bool
  default     = true
}

variable "nim_persistence_size" {
  description = "Size of the persistent volume for model storage (e.g., '100Gi', '220Gi'). Required if persistence is enabled."
  type        = string
  default     = "50Gi" # Điều chỉnh cho model 8B, tăng lên cho 70B
}

variable "nim_gpu_limits" {
  description = "Number of GPUs to allocate for the NIM deployment."
  type        = number
  default     = 1 # Điều chỉnh cho model 8B, tăng lên cho 70B
}

variable "nim_model_name_for_api" {
  description = "Model name used in the API path, e.g., 'meta/llama-3.2-1b-instruct'."
  type        = string
  default     = "meta/llama-3.2-1b-instruct" # Cần khớp với model bạn triển khai
}

variable "base_domain" {
  description = "The base domain name"
  type        = string
  default     = "rafay.local"
}

variable "service_prefix" {
  description = "Prefix for the service hostname"
  type        = string
  default     = "nim"
}