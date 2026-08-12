output "kube_config" {
  value     = rancher2_cluster_v2.rke2.kube_config
  sensitive = true
}
