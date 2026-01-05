resource "kubernetes_namespace" "jhub" {
  metadata { name = var.namespace }
}

resource "random_password" "proxy_secret_token" {
  length  = 64
  special = false
}

resource "helm_release" "jupyterhub" {
  name       = var.release_name
  namespace  = kubernetes_namespace.jhub.metadata[0].name

  # Dùng thẳng URL repo
  repository = "https://jupyterhub.github.io/helm-chart"
  chart      = "jupyterhub"

  version = var.chart_version
  values  = [yamlencode(local.values)]

  timeout           = 1200
  create_namespace  = false
  dependency_update = true
}

locals {
  values = {
    proxy = {
      secretToken = random_password.proxy_secret_token.result
      service     = var.enable_ingress ? { type = "ClusterIP" } : { type = "NodePort" }
    }

    hub = {
      config = {
        JupyterHub = { authenticator_class = "dummy" }
      }
    }

    singleuser = {
      image = { name = var.singleuser_image, tag = var.singleuser_tag }
      storage = { type = "dynamic", capacity = var.storage_size }
      cpu    = { guarantee = 0.5, limit = 2 }
      memory = { guarantee = "512M", limit = "2G" }
    }

    # luôn có cùng keys; bật/tắt bằng enabled
    ingress = {
      enabled     = var.enable_ingress
      hosts       = var.enable_ingress ? [var.ingress_host] : []
      annotations = var.enable_ingress ? { "kubernetes.io/ingress.class" = "nginx" } : {}
      tls         = var.enable_ingress ? [] : []
    }
  }
}
resource "kubernetes_network_policy" "singleuser_allow_to_ollama" {
  metadata {
    name      = "singleuser-allow-to-ollama"
    namespace = var.namespace
  }

  spec {
    pod_selector {
      match_labels = {
        app       = "jupyterhub"
        component = "singleuser-server"
        release   = var.release_name
      }
    }

    policy_types = ["Egress"]

    egress {
      to {
        # match namespace đích
        namespace_selector {
          match_labels = {
            "kubernetes.io/metadata.name" = "ollama"
          }
        }
        # match pod đích theo label (CHỈNH cho đúng label app của bạn)
        pod_selector {
          # match_labels = {
          #   "app.kubernetes.io/name" = "ollama"
          # }
        }
      }

      # cổng dịch vụ
      ports {
        port     = 11434
        protocol = "TCP"
      }
    }

    # (tùy chọn) nếu muốn chắc chắn DNS được phép (thường chart đã cho phép)
    egress {
      to {
        namespace_selector {
          match_labels = {
            "kubernetes.io/metadata.name" = "kube-system"
          }
        }
        pod_selector {
          match_labels = {
            "k8s-app" = "kube-dns"
          }
        }
      }
      ports {
        port     = 53
        protocol = "UDP"
      }
      ports {
        port     = 53
        protocol = "TCP"
      }
    }
  }
}
