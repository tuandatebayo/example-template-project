provider "kubernetes" {
  # config_path = "/home/tuandh/workspace/bcm11-ztka-config.yaml"
}

provider "helm" {
  kubernetes = {
    # config_path = "/home/tuandh/workspace/bcm11-ztka-config.yaml"
  }
}
