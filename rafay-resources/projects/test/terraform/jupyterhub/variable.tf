variable "namespace" {
  description = "Namespace cài JupyterHub"
  type        = string
  default     = "jhub"
}

variable "release_name" {
  description = "Tên release Helm"
  type        = string
  default     = "jupyterhub"
}

variable "enable_ingress" {
  description = "Bật Ingress (true) hay dùng NodePort (false)"
  type        = bool
  default     = false
}

variable "ingress_host" {
  description = "FQDN để truy cập JupyterHub khi bật Ingress (ví dụ: jhub.example.com)"
  type        = string
  default     = "jhub.example.local"
}

variable "chart_version" {
  description = "Phiên bản chart jupyterhub (để trống dùng latest của repo)"
  type        = string
  default     = null
}

variable "singleuser_image" {
  description = "Docker image cho singleuser"
  type        = string
  default     = "jupyter/minimal-notebook"
}

variable "singleuser_tag" {
  description = "Tag image cho singleuser"
  type        = string
  default     = "latest"
}

variable "storage_size" {
  description = "Dung lượng PVC mặc định cho user"
  type        = string
  default     = "10Gi"
}
