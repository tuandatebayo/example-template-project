# Xuất ra hướng dẫn để lấy mật khẩu quản trị ban đầu
output "jenkins_initial_admin_password" {
  description = "Lệnh để lấy mật khẩu quản trị ban đầu của Jenkins."
  value = "kubectl --namespace ${var.jenkins_namespace} get secret jenkins -o jsonpath='{.data.jenkins-admin-password}' | base64 -d; echo"
}

# Xuất ra hướng dẫn để truy cập Jenkins UI
output "jenkins_ui_access" {
  description = "Hướng dẫn truy cập giao diện người dùng của Jenkins."
  value       = "Nếu sử dụng NodePort, hãy lấy IP của một trong các node và truy cập http://<NODE_IP>:${var.jenkins_helm_values.controller.nodePort}. Nếu sử dụng LoadBalancer, hãy lấy địa chỉ IP của LoadBalancer: kubectl --namespace ${var.jenkins_namespace} get svc ${var.jenkins_release_name}"
}
