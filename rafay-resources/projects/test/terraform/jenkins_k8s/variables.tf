# Biến cho namespace của Jenkins
variable "jenkins_namespace" {
  description = "Namespace để triển khai Jenkins."
  type        = string
  default     = "jenkins"
}

# Biến cho tên bản phát hành Helm
variable "jenkins_release_name" {
  description = "Tên của bản phát hành Helm cho Jenkins."
  type        = string
  default     = "jenkins"
}

# Biến cho phiên bản biểu đồ Helm của Jenkins
variable "jenkins_chart_version" {
  description = "Phiên bản của biểu đồ Helm Jenkins để sử dụng."
  type        = string
  default     = null
}

# Biến cho các giá trị tùy chỉnh của biểu đồ Helm
variable "jenkins_helm_values" {
  description = "Các giá trị tùy chỉnh để ghi đè trong biểu đồ Helm của Jenkins."
  # SỬA LỖI: Thay đổi type từ map(any) thành any để cho phép cấu trúc lồng nhau phức tạp.
  type        = any
  default = {
    controller = {
      initContainerEnv = [
        { name = "http_proxy",  value = "http://10.200.1.55:3128" },
        { name = "https_proxy", value = "http://10.200.1.55:3128" },
        { name = "no_proxy",    value = "127.0.0.1,localhost,::1,.svc,.cluster.local,kubernetes.default.svc,10.0.0.0/8,*.svc.cluster.local,cluster.local" },
        # Biến để Jenkins update plugin không lỗi proxy
        { name = "JENKINS_UC",  value = "https://updates.jenkins.io" },
        { name = "JENKINS_UC_EXPERIMENTAL", value = "https://updates.jenkins.io" },
        { name = "JENKINS_INCREMENTALS_REPO_MIRROR", value = "https://repo.jenkins-ci.org/incrementals" },
        { name = "JENKINS_PLUGIN_INFO", value = "https://updates.jenkins.io/plugin-versions.json" },
        # JVM options cho proxy (nếu cần)
        { name = "_JAVA_OPTIONS", value = "-Dhttp.proxyHost=10.200.1.55 -Dhttp.proxyPort=3128 -Dhttps.proxyHost=10.200.1.55 -Dhttps.proxyPort=3128 -Dhttp.nonProxyHosts=\"localhost|127.0.0.1|*.svc|*.cluster.local\"" }
      ]

      # Cấu hình JCasC (Jenkins Configuration as Code)
      JCasC = {
        defaultConfig = true
      }
      # Loại service để truy cập Jenkins. NodePort cho môi trường local/test, LoadBalancer cho môi trường cloud
      serviceType = "NodePort"
      # servicePort = 8080 # Port mặc định
      nodePort = 32000 # Chỉ áp dụng khi serviceType là NodePort
    }
    agent = {
      # Cấu hình cho các agent pod
      env = [
        { name = "http_proxy", value = "http://10.200.1.55:3128" },
        { name = "https_proxy", value = "http://10.200.1.55:3128" },
        { name = "no_proxy", value = "127.0.0.1,localhost,::1,.svc,.cluster.local,kubernetes.default.svc,10.0.0.0/8,*.svc.cluster.local,cluster.local" }
      ]

      resources = {
        requests = {
          cpu    = "500m"
          memory = "512Mi"
        }
        limits = {
          cpu    = "1"
          memory = "1Gi"
        }
      }
    }
    # Cấu hình lưu trữ ổn định cho Jenkins
    persistence = {
      enabled = true
      size    = "8Gi"
    }
  }
}