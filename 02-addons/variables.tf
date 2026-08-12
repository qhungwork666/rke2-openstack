# Rancher
variable "rancher_url" {
  type        = string
  description = "Rancher URL"
}

variable "rancher_token" {
  type        = string
  sensitive   = true
  description = "Rancher API Token (Bearer Token)"
}

# Cluster
variable "cluster_name" {
  type        = string
  description = "Cluster Name"
}

# Helm: Cluster AutoScaler

variable "cluster_autoscaler_chart_version" {
  type        = string
  description = "Version Helm chart cluster-autoscaler"
}

variable "cluster_autoscaler_values_file" {
  type        = string
  description = "Path values.yaml cluster-autoscaler"
  default     = "./helm/cluster-autoscaler-values.yaml"
}