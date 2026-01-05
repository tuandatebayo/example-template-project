# Tạo Namespace (nếu được bật)
resource "kubernetes_namespace" "nim_ns" {
  count = var.create_namespace ? 1 : 0
  metadata {
    name = var.kubernetes_namespace
    labels = {
      "name" = var.kubernetes_namespace
    }
  }
}

# Secret để kéo image từ NGC (docker-registry)
resource "kubernetes_secret" "ngc_docker_secret" {
  metadata {
    name      = var.image_pull_secret_name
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

# Secret chứa NVIDIA_API_KEY để dịch vụ NIM sử dụng
resource "kubernetes_secret" "nvidia_api_key_secret" {
  metadata {
    name      = var.nvidia_api_secret_name
    namespace = var.kubernetes_namespace
  }
  type = "Opaque"
  data = {
    NGC_API_KEY = var.ngc_api_key
  }
  depends_on = [kubernetes_namespace.nim_ns]
}

# Triển khai NIM PaddleOCR bằng Helm
resource "helm_release" "nim_paddleocr" {
  name       = var.nim_paddleocr_release_name
  chart      = var.nim_paddleocr_chart_repository
  namespace  = var.kubernetes_namespace

  repository_username = "$oauthtoken"
  repository_password = var.ngc_api_key

  values = [
    yamlencode({
      ngcAPIKeySecretName = kubernetes_secret.nvidia_api_key_secret.metadata[0].name
      imagePullSecrets = [
        { name = kubernetes_secret.ngc_docker_secret.metadata[0].name }
      ]
      # THÊM CÁC GIÁ TRỊ TÙY CHỈNH CHO PADDLEOCR TẠI ĐÂY NẾU CẦN
      # Ví dụ (bạn cần kiểm tra values.yaml của chart):
      resources = {
        limits = {
          "nvidia.com/gpu" = 1
        }
      }
      # model = {
      #   language = "en" # Hoặc các ngôn ngữ được hỗ trợ khác
      # }
    })
  ]

  depends_on = [
    helm_release.nim_paddleocr,
    kubernetes_secret.ngc_docker_secret,
    kubernetes_secret.nvidia_api_key_secret,
    kubernetes_namespace.nim_ns
  ]

  # atomic = true
  # timeout = 600 # 10 phút
}

data "kubernetes_service" "nim_paddleocr_service" {
  metadata {
    name      = "${var.nim_paddleocr_release_name}-nvidia-nim-paddleocr"
    namespace = var.kubernetes_namespace
  }

  depends_on = [
    helm_release.nim_paddleocr
  ]
}

###################################################
resource "kubernetes_deployment" "ocr_ui" {
  metadata {
    name      = "ocr-ui"
    namespace = var.kubernetes_namespace
    labels = {
      app = "ocr-ui"
    }
  }

  spec {
    replicas = 1

    selector {
      match_labels = {
        app = "ocr-ui"
      }
    }

    template {
      metadata {
        labels = {
          app = "ocr-ui"
        }
      }

      spec {
        container {
          name  = "ocr-ui"
          image = "tuandatebayo/streamlit-ocr"
          #data.kubernetes_service.nim_paddleocr_service.spec[0].cluster_ip
          args = [
            "http://${data.kubernetes_service.nim_paddleocr_service.spec[0].cluster_ip}:8000/v1/infer",
          ]

          port {
            container_port = 8501
          }
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "ocr_ui" {
  metadata {
    name      = "ocr-ui-service"
    namespace = var.kubernetes_namespace
  }
  spec {
    selector = {
      app = "ocr-ui" # Thay thế bằng selector đúng của bạn
    }
    port {
      port        = 8501
      target_port = 8501 # Hoặc target port của pod
      protocol    = "TCP"
    }
    type = "ClusterIP" # Hoặc NodePort, LoadBalancer tùy theo nhu cầu
  }
}

resource "random_string" "suffix_string" {
  length  = 6
  special = false # Không có ký tự đặc biệt
  upper   = false # Chỉ chữ thường
  numeric = true  # Cho phép số
  lower   = true  # Cho phép chữ thường
  # keepers = { ... } # Tương tự như random_id
}

###################################################

resource "kubernetes_ingress_v1" "paddleocr_ingress" {
  depends_on = [
    kubernetes_service_v1.ocr_ui
  ]

  metadata {
    name      = "paddleocr-ingress"
    namespace = var.kubernetes_namespace
    # annotations = {
    #   "nginx.ingress.kubernetes.io/ssl-redirect" = "true"
    # }
  }

  spec {
    ingress_class_name = "nginx"

    # tls {
    #   hosts       = ["rafay.local"]
    #   secret_name = "rafay-tls"  # bạn cần tạo secret TLS này trước
    # }

    rule {
      host = "${var.service_prefix}-${random_string.suffix_string.result}.${var.base_domain}"

      http {
        path {
          path      = "/"
          path_type = "Prefix"

          backend {
            service {
              name = kubernetes_service_v1.ocr_ui.metadata[0].name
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
              name = data.kubernetes_service.nim_paddleocr_service.metadata[0].name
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
