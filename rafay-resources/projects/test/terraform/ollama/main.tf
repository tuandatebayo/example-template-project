# Namespace
resource "kubernetes_namespace" "ollama" {
  metadata {
    name = var.ollama_namespace
    labels = {
      app = "ollama"
    }
  }
}

resource "kubernetes_service" "ollama_headless" {
  depends_on = [
    kubernetes_namespace.ollama
  ]
  
  metadata {
    name      = "ollama-headless" # Tên này phải khớp với 'service_name' trong StatefulSet
    namespace = kubernetes_namespace.ollama.metadata[0].name
    labels = {
      app = "ollama"
    }
  }

  spec {
    # 'None' biến đây thành một Headless Service.
    cluster_ip = "None"

    # Selector phải khớp với nhãn của Pod trong StatefulSet
    selector = {
      app = "ollama"
    }

    port {
      name        = "api"
      port        = 11434
      target_port = "api"
    }
  }
}


# StatefulSet
resource "kubernetes_stateful_set" "ollama" {
  depends_on = [
    kubernetes_namespace.ollama,
    kubernetes_service.ollama_headless # Phụ thuộc vào Headless Service
  ]
  
  metadata {
    name      = "ollama"
    namespace = kubernetes_namespace.ollama.metadata[0].name
    labels = {
      app = "ollama"
    }
  }

  spec {
    replicas     = var.ollama_replicas
    service_name = kubernetes_service.ollama_headless.metadata[0].name

    selector {
      match_labels = {
        app = "ollama"
      }
    }

    template {
      metadata {
        labels = {
          app = "ollama"
        }
      }

      spec {
        # Nếu cluster GPU có taint, bật các dòng dưới (tùy môi trường)
        # toleration {
        #   key      = "nvidia.com/gpu"
        #   operator = "Exists"
        #   effect   = "NoSchedule"
        # }
        # node_selector = { "nvidia.com/gpu.present" = "true" }
        container {
          name  = "ollama"
          image = var.ollama_image

          port {
            container_port = 11434
            name           = "api"
          }
          env {
            name  = "OLLAMA_HOST"
            value = "0.0.0.0:11434"
          }
          liveness_probe {
            # http_get {
            #   path = "/"
            #   port = "api"
            # }
            tcp_socket { port = "api" }
            initial_delay_seconds = 15
            period_seconds        = 10
          }

          readiness_probe {
            # http_get {
            #   path = "/api/version"
            #   port = "api"
            # }
            tcp_socket { port = "api" }
            initial_delay_seconds = 5
            period_seconds        = 10
          }
          
          startup_probe {
            tcp_socket { port = "api" }
            failure_threshold = 60   # 60 * 10s = 600s
            period_seconds    = 10
          }
          
          dynamic "env" {
            for_each = compact([var.http_proxy])
            content { 
              name = "HTTP_PROXY"
              value = var.http_proxy
            }
          }
          dynamic "env" {
            for_each = compact([var.https_proxy != "" ? var.https_proxy : var.http_proxy])
            content { 
              name  = "HTTPS_PROXY"
              value = var.https_proxy != "" ? var.https_proxy : var.http_proxy
            }
          }
          env { 
            name = "NO_PROXY"
            value = var.no_proxy
          }
          # lower-case (một số lib chỉ đọc lower-case)
          dynamic "env" {
            for_each = compact([var.http_proxy])
            content { 
              name = "http_proxy"
              value = var.http_proxy
            }
          }
          dynamic "env" {
            for_each = compact([var.https_proxy != "" ? var.https_proxy : var.http_proxy])
            content { 
              name  = "https_proxy"
              value = var.https_proxy != "" ? var.https_proxy : var.http_proxy
            }
          }
          env { 
            name = "no_proxy"
            value = var.no_proxy
          }

          resources {
            limits = merge(
              {
                cpu    = var.ollama_cpu_limit
                memory = var.ollama_mem_limit
              },
              var.ollama_gpu_count > 0 ? { "nvidia.com/gpu" = var.ollama_gpu_count } : {}
            )

            requests = {
              cpu    = var.ollama_cpu_request
              memory = var.ollama_mem_request
            }
          }

          volume_mount {
            name       = "models"
            mount_path = "/root/.ollama"
          }
        }
      }
    }
    # Sử dụng volume_claim_template để tự động tạo PVC cho mỗi Pod
    volume_claim_template {
      metadata {
        name = "models" # Phải khớp với 'name' trong 'volume_mount' ở trên
      }
      spec {
        access_modes = ["ReadWriteOnce"]
        
        storage_class_name = var.ollama_storage_class

        resources {
          requests = {
            storage = var.ollama_storage_size
          }
        }
      }
    }
  }
}

# Service
resource "kubernetes_service" "ollama" {
  metadata {
    name      = "ollama"
    namespace = kubernetes_namespace.ollama.metadata[0].name
    labels = {
      app = "ollama"
    }
    annotations = var.ollama_annotations
  }

  spec {
    selector = {
      app = "ollama"
    }

    port {
      name        = "api"
      port        = 11434
      target_port = 11434
      node_port   = var.ollama_service_type == "NodePort" && var.ollama_node_port != 0 ? var.ollama_node_port : null
    }

    type = var.ollama_service_type
  }
}