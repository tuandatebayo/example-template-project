provider "kubernetes" {
}

# Cấu hình provider Helm
provider "helm" {
  kubernetes {
  }
}