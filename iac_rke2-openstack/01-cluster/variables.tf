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

variable "kubernetes_version" {
  type        = string
  default     = "v1.30.4+rke2r1"
  description = "RKE2 version"
}

variable "control_plane_count" {
  type        = number
  default     = 1
  description = "Control plane count"
}

variable "worker_pools" {
  description = "Worker pools config"
  type = map(object({
    flavor_name                    = string  
    quantity                       = number
    drain_before_delete            = optional(bool, true)
    unhealthy_node_timeout_seconds = optional(number, 0)
    machine_labels                 = optional(map(string), {})
    machine_deployment_annotations = optional(map(string), {})
    taints = optional(list(object({
      key    = string
      value  = string
      effect = string
    })), [])
  }))
}

# OpenStack Auth
variable "os_auth_url" {
  type        = string
  description = "Identity API Endpoint OpenStack (v3)"
}

variable "os_username" {
  type        = string
  description = "OpenStack username"
}

variable "os_password" {
  type        = string
  sensitive   = true
  description = "OpenStack password"
}

variable "os_project_name" {
  type        = string
  description = "OpenStack Project/Tenant"
}

variable "os_domain_name" {
  type        = string
  description = "Domain name"
}

variable "os_region" {
  type        = string
  description = "Region"
}

variable "os_private_key_path" {
  type        = string
  description = "Private key path"
}

# OpenStack Resources
variable "os_availability_zone" {
  type        = string
  description = "AZ"
}

variable "os_image_name" {
  type        = string
  description = "Image Name"
}

variable "os_network_name" {
  type        = string
  description = "Network name"
}

variable "os_keypair_name" {
  type        = string
  description = "Keypair SSH"
}

variable "os_sec_groups" {
  type        = string
  default     = "default"
  description = "Security Groups"
}

variable "os_flavor_control_plane" {
  type        = string
  description = "Resource Control Plane"
}

variable "os_volume_size" {
  type        = string
  description = "Volime size"
}

variable "os_volume_type" {
  type        = string
  description = "Volime type"
}