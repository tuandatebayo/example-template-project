resource "kubernetes_namespace_v1" "ns" {
  metadata { name = var.namespace_name }
}

# Headless Service cho StatefulSet (bắt buộc có serviceName tham chiếu)
resource "kubernetes_service_v1" "headless" {
  metadata {
    name      = "${var.app_name}-headless"
    namespace = kubernetes_namespace_v1.ns.metadata[0].name
    labels = { app = var.app_name }
  }
  spec {
    cluster_ip = "None"
    selector = { app = var.app_name }
    port { 
        name = "http"
        port = 6333
        target_port = 6333
    }
    port { 
        name = "grpc"
        port = 6334
        target_port = 6334
    }
  }
}

# Service publish HTTP/GRPC
resource "kubernetes_service_v1" "svc" {
  metadata {
    name      = "${var.app_name}-svc"
    namespace = kubernetes_namespace_v1.ns.metadata[0].name
    labels    = { app = var.app_name }
    annotations = var.enable_prometheus_annotations ? {
      "prometheus.io/scrape" = "true"
      "prometheus.io/port"   = "6333"
      "prometheus.io/path"   = "/metrics"
    } : null
  }

  spec {
    selector = { app = var.app_name }
    type     = var.service_type

    port {
      name        = "http"
      port        = 6333
      target_port = 6333
      node_port   = var.service_type == "NodePort" ? var.http_node_port : null
    }
    port {
      name        = "grpc"
      port        = 6334
      target_port = 6334
      node_port   = var.service_type == "NodePort" ? var.grpc_node_port : null
    }
  }
}

# Optional config.yaml
resource "kubernetes_config_map_v1" "cfg" {
  count = length(trimspace(var.config_yaml)) > 0 ? 1 : 0
  metadata {
    name      = "${var.app_name}-config"
    namespace = kubernetes_namespace_v1.ns.metadata[0].name
  }
  data = {
    "production.yaml" = var.config_yaml
  }
}

# StatefulSet với PVC (volumeClaimTemplates)
resource "kubernetes_stateful_set_v1" "qdrant" {
  metadata {
    name      = var.app_name
    namespace = kubernetes_namespace_v1.ns.metadata[0].name
    labels    = { app = var.app_name }
  }

  spec {
    service_name = kubernetes_service_v1.headless.metadata[0].name
    replicas     = var.replicas

    selector {
      match_labels = { app = var.app_name }
    }

    template {
      metadata {
        labels = { app = var.app_name }
      }

      spec {
        # Nếu bị lỗi quyền ghi PVC, có thể cân nhắc bật fsGroup
        # security_context {
        #   fs_group = 1000
        # }

        container {
          name  = var.app_name
          image = "${var.image_repo}:${var.image_tag}"
          image_pull_policy = "IfNotPresent"

          port { 
            name = "http"
            container_port = 6333
          }
          port { 
            name = "grpc"
            container_port = 6334
          }

          # Mount config.yaml nếu có
          dynamic "volume_mount" {
            for_each = length(trimspace(var.config_yaml)) > 0 ? [1] : []
            content {
              name       = "config"
              mount_path = "/qdrant/config/production.yaml"
              sub_path   = "production.yaml"
              read_only  = true
            }
          }

          volume_mount {
            name       = "data"
            mount_path = "/qdrant/storage"
          }

          resources {
            requests = {
              cpu    = var.cpu_request
              memory = var.mem_request
            }
            limits = {
              cpu    = var.cpu_limit
              memory = var.mem_limit
            }
          }

          # Qdrant REST / returns JSON; /metrics for Prometheus
          liveness_probe {
            http_get { 
                path = "/"
                port = 6333 
            }
            initial_delay_seconds = 15
            period_seconds        = 10
            timeout_seconds       = 3
            failure_threshold     = 6
          }
          readiness_probe {
            http_get { 
                path = "/"
                port = 6333
            }
            initial_delay_seconds = 5
            period_seconds        = 5
            timeout_seconds       = 2
            failure_threshold     = 6
          }
        }

        # Volume cho config.yaml
        dynamic "volume" {
          for_each = length(trimspace(var.config_yaml)) > 0 ? [1] : []
          content {
            name = "config"
            config_map {
              name = kubernetes_config_map_v1.cfg[0].metadata[0].name
            }
          }
        }
      }
    }

    volume_claim_template {
      metadata {
        name = "data"
      }
      spec {
        access_modes = ["ReadWriteOnce"]
        resources {
          requests = { storage = var.storage_size }
        }
        storage_class_name = var.storage_class_name
      }
    }
  }
}

# Ingress HTTP (tuỳ chọn)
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
              port { number = 6333 }
            }
          }
        }
      }
    }
  }
}
