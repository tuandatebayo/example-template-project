variable "ngc_api_key" {
  description = "Your NVIDIA NGC API Key."
  type        = string
  sensitive   = true
}

variable "kubernetes_namespace" {
  description = "Kubernetes namespace to deploy NIM PaddleOCR into."
  type        = string
  default     = "nim-ocr" 
}

variable "create_namespace" {
  description = "Whether to create the Kubernetes namespace if it doesn't exist."
  type        = bool
  default     = true
}

variable "nim_paddleocr_release_name" {
  description = "Helm release name for NIM PaddleOCR."
  type        = string
  default     = "paddleocr-nim"
}

variable "nim_paddleocr_chart_repository" {
  description = "Repository URL for the NIM PaddleOCR Helm chart."
  type        = string
  default     = "https://helm.ngc.nvidia.com/nim/baidu/charts/nvidia-nim-paddleocr-1.3.0.tgz"
}

variable "image_pull_secret_name" {
  description = "Name for the Kubernetes secret to pull images from NGC."
  type        = string
  default     = "ngc-secret"
}

variable "nvidia_api_secret_name" {
  description = "Name for the Kubernetes secret containing the NVIDIA_API_KEY for the service."
  type        = string
  default     = "ngc-api"
}

variable "base_domain" {
  description = "The base domain name"
  type        = string
  default     = "rafay.local"
}

variable "service_prefix" {
  description = "Prefix for the service hostname"
  type        = string
  default     = "nim-ocr"
}