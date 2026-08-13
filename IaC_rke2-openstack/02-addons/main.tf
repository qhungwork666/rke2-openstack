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

locals {
  kubeconfig = data.terraform_remote_state.cluster.outputs.kube_config

  occm_cloud_config = <<-EOT
    [Global]
    auth-url=${var.os_auth_url}
    username=${var.os_username}
    password=${var.os_password}
    tenant-name=${var.os_project_name}
    domain-name=${var.os_domain_name}
    region=${var.os_region}
    tls-insecure=${var.os_insecure}

    [LoadBalancer]
    enabled=true
    floating-network-id=${var.os_lb_floating_network_id}
    subnet-id=${var.os_lb_subnet_id}
    ${var.os_lb_member_subnet_id != null ? "member-subnet-id=${var.os_lb_member_subnet_id}" : ""}
    create-monitor=${var.os_lb_create_monitor}
  EOT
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

resource "kubernetes_secret_v1" "openstack_cloud_config" {
  metadata {
    name      = "cloud-config"
    namespace = "kube-system"
  }

  type = "Opaque"

  data = {
    "cloud.conf" = local.occm_cloud_config
  }
}

resource "helm_release" "openstack_cloud_controller_manager" {
  name       = "openstack-cloud-controller-manager"
  namespace  = "kube-system"
  repository = "https://kubernetes.github.io/cloud-provider-openstack"
  chart      = "openstack-cloud-controller-manager"
  version    = var.openstack_ccm_chart_version

  values = [
    templatefile("${path.module}/helm/openstack-cloud-controller-manager-values.yaml", {
      cluster_name = var.cluster_name
    })
  ]

  wait    = true
  timeout = 900

  depends_on = [
    kubernetes_secret_v1.openstack_cloud_config
  ]
}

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
      value = var.cluster_name
    }
  ]

  wait    = true
  timeout = 600

  depends_on = [
      kubernetes_secret_v1.cluster_autoscaler_config
    ]
}
