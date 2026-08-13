variable "cluster_name" {
  type        = string
  description = "RKE2 cluster name"
}

variable "rancher_url" {
  type = string
}

variable "rancher_token" {
  type      = string
  sensitive = true
}

variable "os_auth_url" {
  type = string
}

variable "os_username" {
  type = string
}

variable "os_password" {
  type      = string
  sensitive = true
}

variable "os_domain_name" {
  type = string
}

variable "os_project_name" {
  type = string
}

variable "os_region" {
  type = string
}

variable "os_insecure" {
  type    = bool
  default = false
}

variable "os_lb_subnet_id" {
  type        = string
  description = "Subnet where the Octavia VIP is created"
}

variable "os_lb_floating_network_id" {
  type        = string
  description = "External network used for the Octavia floating IP"
}

variable "os_lb_member_subnet_id" {
  type        = string
  default     = null
  description = "Optional subnet where backend members are located"
}

variable "os_lb_create_monitor" {
  type        = bool
  default     = false
  description = "Create Octavia health monitors"
}

variable "openstack_ccm_chart_version" {
  type        = string
  description = "OpenStack CCM Helm chart version. Select a version compatible with the cluster Kubernetes version."
  default     = "2.36.2"
}

variable "cluster_autoscaler_chart_version" {
  type    = string
  default = "9.44.0"
}

variable "cluster_autoscaler_values_file" {
  type    = string
  default = "./helm/cluster-autoscaler-values.yaml"
}