resource "kubernetes_namespace_v1" "ns" {
  metadata { name = var.namespace_name }
}

resource "kubernetes_deployment_v1" "app" {
  metadata {
    name      = var.app_name
    namespace = kubernetes_namespace_v1.ns.metadata[0].name
    labels = {
      app = var.app_name
    }
  }

  spec {
    replicas = var.replicas

    selector {
      match_labels = { app = var.app_name }
    }

    template {
      metadata {
        labels = { app = var.app_name }
      }

      spec {
        container {
          name  = var.app_name
          image = "${var.image_repo}:${var.image_tag}"

          image_pull_policy = "Always" # để luôn kéo bản mới khi tag 'latest'

          port {
            container_port = var.container_port
          }

          env {
            name  = "QDRANT_HOST"
            value = var.qdrant_host
          }
          env {
            name  = "QDRANT_PORT"
            value = tostring(var.qdrant_port)
          }
          env {
            name  = "OLLAMA_BASE_URL"
            value = var.ollama_base_url
          }

          resources {
            limits = {
              cpu    = var.cpu_limit
              memory = var.mem_limit
            }
            requests = {
              cpu    = var.cpu_request
              memory = var.mem_request
            }
          }

          liveness_probe {
            http_get {
              path = "/"
              port = var.container_port
            }
            initial_delay_seconds = 15
            period_seconds        = 10
          }

          readiness_probe {
            http_get {
              path = "/"
              port = var.container_port
            }
            initial_delay_seconds = 5
            period_seconds        = 5
          }
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "svc" {
  metadata {
    name      = "${var.app_name}-svc"
    namespace = kubernetes_namespace_v1.ns.metadata[0].name
    labels = {
      app = var.app_name
    }
  }

  spec {
    selector = {
      app = var.app_name
    }

    type = var.service_type

    port {
      name        = "http"
      port        = var.container_port
      target_port = var.container_port
      # Không set node_port để K8s tự cấp nếu là NodePort
    }
  }
}

# Ingress (tuỳ chọn)
resource "kubernetes_ingress_v1" "ing" {
  count = var.enable_ingress ? 1 : 0

  metadata {
    name      = "${var.app_name}-ing"
    namespace = kubernetes_namespace_v1.ns.metadata[0].name
    annotations = {
      "kubernetes.io/ingress.class" = "nginx"
    }
  }

  spec {
    dynamic "tls" {
      for_each = var.ingress_tls_secret_name != "" ? [1] : []
      content {
        secret_name = var.ingress_tls_secret_name
        hosts       = [var.ingress_host]
      }
    }

    rule {
      host = var.ingress_host
      http {
        path {
          path      = "/"
          path_type = "Prefix"
          backend {
            service {
              name = kubernetes_service_v1.svc.metadata[0].name
              port {
                number = var.container_port
              }
            }
          }
        }
      }
    }
  }
}
