output "kube_config" {
  value     = rancher2_cluster_v2.rke2.kube_config
  sensitive = true
}

output "cluster_id" {
  value = rancher2_cluster_v2.rke2.id
}

output "cluster_name" {
  value = rancher2_cluster_v2.rke2.name
}