locals {
  kubernetes_namespace = "kube-system"
  openstack_ccm_name   = "openstack-cloud-controller-manager"
  kube_config = yamldecode(data.terraform_remote_state.cluster.outputs.kube_config)
  kube_host   = local.kube_config["clusters"][0]["cluster"]["server"]
  kube_ca     = base64decode(local.kube_config["clusters"][0]["cluster"]["certificate-authority-data"])
  kube_token  = local.kube_config["users"][0]["user"]["token"]  
}