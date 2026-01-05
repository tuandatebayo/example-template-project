# Tạo một namespace riêng cho Jenkins
resource "kubernetes_namespace" "jenkins_ns" {
  metadata {
    name = var.jenkins_namespace
  }
}

# Triển khai Jenkins bằng biểu đồ Helm
resource "helm_release" "jenkins" {
  # Phụ thuộc vào việc tạo namespace trước
  depends_on = [kubernetes_namespace.jenkins_ns]

  # Tên bản phát hành
  name       = var.jenkins_release_name
  # Namespace để cài đặt
  namespace  = var.jenkins_namespace

  # Kho chứa biểu đồ Helm của Jenkins
  repository = "https://charts.jenkins.io"
  # Tên biểu đồ
  chart      = "jenkins"
  # Phiên bản biểu đồ
  version    = var.jenkins_chart_version

  # Các giá trị tùy chỉnh được truyền vào biểu đồ Helm
  # Chúng ta sử dụng hàm `yamldecode` để chuyển đổi map thành chuỗi YAML
  values = [
    yamlencode(var.jenkins_helm_values)
  ]

  # Đợi cho tất cả các tài nguyên được sẵn sàng
  wait = true
  # Thời gian chờ tối đa
  timeout = 600
}