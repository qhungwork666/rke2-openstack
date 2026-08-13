terraform {
  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.1"
    }   
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 3.0"
    }    
  }
}

data "terraform_remote_state" "cluster" {
  backend = "local"
  config = {
    path = "../01-cluster/terraform.tfstate"
  }
}

provider "helm" {
  kubernetes = {
    host                   = local.kube_host
    cluster_ca_certificate = local.kube_ca
    token                  = local.kube_token
  }
}

provider "kubernetes" {
  host                   = local.kube_host
  cluster_ca_certificate = local.kube_ca
  token                  = local.kube_token
}


# HELM — Cluster Autoscaler

resource "kubernetes_secret_v1" "cluster_autoscaler_config" {
  metadata {
    name      = "cluster-autoscaler-config"
    namespace = "kube-system"
  }

  type = "Opaque"

  data = {
    "cluster-autoscaler-config.yaml" = yamlencode({
        url              = var.rancher_url
        token            = var.rancher_token
        clusterName      = var.cluster_name
        clusterNamespace = "fleet-default"
      })
  }

}

resource "helm_release" "cluster_autoscaler" {
  name       = "cluster-autoscaler"
  repository = "https://kubernetes.github.io/autoscaler"
  chart      = "cluster-autoscaler"
  namespace  = "kube-system"
  version    = var.cluster_autoscaler_chart_version

  values = [
    file(var.cluster_autoscaler_values_file)
  ]

  set = [
    {
      name  = "autoDiscovery.clusterName"
      value = "var.cluster_name"
    }
  ]
depends_on = [
    kubernetes_secret_v1.cluster_autoscaler_config
  ]
}