terraform {
  required_version = ">= 1.5.0"
  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.13"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.30"
    }
    flux = {
      source  = "fluxcd/flux"
      version = "~> 1.3"
    }
    gitea = {
      source  = "go-gitea/gitea"
      version = "~> 0.5"
    }
  }
}

provider "kubernetes" {
  config_path = var.kube_config_path
}

provider "helm" {
  kubernetes {
    config_path = var.kube_config_path
  }
}

provider "gitea" {
  base_url = "https://git.${var.homelab_domain}"
  username = var.gitea_admin_username
  password = var.gitea_admin_password
}

provider "flux" {
  kubernetes = {
    config_path = var.kube_config_path
  }
  git = {
    url = "https://git.${var.homelab_domain}/${var.gitea_admin_username}/homelab-gitops.git"
    http = {
      username = var.gitea_admin_username
      password = var.gitea_admin_password
    }
  }
}
