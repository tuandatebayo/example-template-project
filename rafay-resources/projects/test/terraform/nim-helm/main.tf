# Bước 1 (một phần): Tạo Namespace
resource "kubernetes_namespace" "nim_ns" {
  count = var.create_namespace ? 1 : 0
  metadata {
    name = var.kubernetes_namespace
    labels = {
      "name" = var.kubernetes_namespace
    }
  }
}
resource "kubernetes_secret" "ngc_docker_secret" {
  metadata {
    name      = "ngc-secret"
    namespace = var.kubernetes_namespace
  }
  type = "kubernetes.io/dockerconfigjson"
  data = {
    ".dockerconfigjson" = jsonencode({
      auths = {
        "nvcr.io" = {
          username = "$oauthtoken"
          password = var.ngc_api_key
          auth     = base64encode("$oauthtoken:${var.ngc_api_key}")
        }
      }
    })
  }
  depends_on = [kubernetes_namespace.nim_ns]
}

# Secret chứa NGC API Key để tải mô hình
resource "kubernetes_secret" "ngc_api_secret" {
  metadata {
    name      = "ngc-api"
    namespace = var.kubernetes_namespace
  }
  type = "Opaque" # Mặc định là Opaque
  data = {
    NGC_API_KEY = var.ngc_api_key
  }
  depends_on = [kubernetes_namespace.nim_ns]
}

# Bước 3 & 4: Triển khai bằng Helm
# Chuẩn bị nội dung cho values.yaml
locals {
  helm_values = {

    image = {
      repository = var.nim_image_repository
      tag        = var.nim_image_tag
    }
    model = {
      ngcAPISecret = kubernetes_secret.ngc_api_secret.metadata[0].name
    }
    persistence = {
      enabled = var.nim_persistence_enabled
      size = var.nim_persistence_enabled ? var.nim_persistence_size : null
    }
    resources = {
      limits = {
        "nvidia.com/gpu" = var.nim_gpu_limits
      }
    }
    imagePullSecrets = [
      { name = kubernetes_secret.ngc_docker_secret.metadata[0].name }
    ]
  }
}

resource "helm_release" "nim_llm" {
  name       = var.nim_release_name
  chart   = "https://helm.ngc.nvidia.com/nim/charts/nim-llm-1.7.0.tgz"
  namespace  = var.kubernetes_namespace

  # Xác thực với NGC Helm repository
  repository_username = "$oauthtoken"
  repository_password = var.ngc_api_key

  # Truyền các giá trị tùy chỉnh
  # Sử dụng yamlencode để chuyển map thành chuỗi YAML
  values = [
    yamlencode(local.helm_values)
  ]

  # Đảm bảo secrets đã được tạo trước khi helm install
  depends_on = [
    kubernetes_secret.ngc_docker_secret,
    kubernetes_secret.ngc_api_secret,
    kubernetes_namespace.nim_ns
  ]
}

data "kubernetes_service" "nim_service" {
  metadata {
    name      = "${var.nim_release_name}-nim-llm" # Adjust this based on the actual service name created by the Helm chart
    namespace = var.kubernetes_namespace
  }

  depends_on = [
    helm_release.nim_llm
  ]
}

# Output the NodePort
output "nim_service_node_port" {
  description = "The NodePort of the NIM LLM service"
  value       = data.kubernetes_service.nim_service
}

output "nim_service_cluster_ip" {
  description = "ClusterIP of the NIM LLM service"
  value       = data.kubernetes_service.nim_service.spec[0].cluster_ip
}
########################################

resource "kubernetes_deployment" "nim_ui" {
  metadata {
    name      = "nim-ui"
    namespace = var.kubernetes_namespace
    labels = {
      app = "nim-ui"
    }
  }

  spec {
    replicas = 1

    selector {
      match_labels = {
        app = "nim-ui"
      }
    }

    template {
      metadata {
        labels = {
          app = "nim-ui"
        }
      }

      spec {
        container {
          name  = "nim-ui"
          image = "tuandatebayo/nim-ui:1.0"

          args = [
            "--",
            "--url", "http://${data.kubernetes_service.nim_service.spec[0].cluster_ip}:8000/v1",
            "--model", var.nim_model_name_for_api
          ]

          port {
            container_port = 8501
          }
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "nim_ui" {
  metadata {
    name      = "nim-ui-service"
    namespace = var.kubernetes_namespace
  }
  spec {
    selector = {
      app = "nim-ui" # Thay thế bằng selector đúng của bạn
    }
    port {
      port        = 8501
      target_port = 8501 # Hoặc target port của pod
      protocol    = "TCP"
    }
    type = "ClusterIP" # Hoặc NodePort, LoadBalancer tùy theo nhu cầu
  }
}

# Tạo một hậu tố ngẫu nhiên bằng random_string
resource "random_string" "suffix_string" {
  length  = 6
  special = false # Không có ký tự đặc biệt
  upper   = false # Chỉ chữ thường
  numeric = true  # Cho phép số
  lower   = true  # Cho phép chữ thường
  # keepers = { ... } # Tương tự như random_id
}

resource "kubernetes_ingress_v1" "nim_ingress" {
  depends_on = [
    kubernetes_service_v1.nim_ui
  ]

  metadata {
    name      = "nim-ingress"
    namespace = var.kubernetes_namespace
    # annotations = {
    #   "nginx.ingress.kubernetes.io/ssl-redirect" = "true"
    # }
  }

  spec {
    ingress_class_name = "nginx"
    # tls {
    #   hosts       = ["${var.service_prefix}-${random_string.suffix_string.result}.${var.base_domain}"]
    #   secret_name = "rafay-wildcard-tls" # Cần wildcard cert
    # }

    rule {
      host = "${var.service_prefix}-${random_string.suffix_string.result}.${var.base_domain}" # Ví dụ: nim-s3f2d4.rafay.local
      http {
        path {
          path      = "/"
          path_type = "Prefix"

          backend {
            service {
              name = kubernetes_service_v1.nim_ui.metadata[0].name
              port {
                number = 8501
              }
            }
          }
        }
      }
    }
    
    rule {
      host = "api-${random_string.suffix_string.result}.${var.base_domain}" # Ví dụ: nim-s3f2d4.rafay.local
      http {
        path {
          path      = "/"
          path_type = "Prefix"

          backend {
            service {
              name = data.kubernetes_service.nim_service.metadata[0].name
              port {
                number = 8000
              }
            }
          }
        }
      }
    }
  }
}