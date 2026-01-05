provider "kubernetes" {
  # config_path = "/home/tuandh/workspace/git/rafay-git-2/rafay-resources/projects/test/terraform/jupyterhub/bcm11-ztka-config.yaml"
}

provider "helm" {
  kubernetes = {
    # config_path = "/home/tuandh/workspace/git/rafay-git-2/rafay-resources/projects/test/terraform/jupyterhub/bcm11-ztka-config.yaml"
  }
}
