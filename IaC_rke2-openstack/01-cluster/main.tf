terraform {
  required_providers {
    rancher2 = {
      source  = "rancher/rancher2"
      version = "~> 13.1"
    }   
  }
}

provider "rancher2" {
  api_url   = var.rancher_url
  token_key = var.rancher_token
  insecure  = true   
}
# Rancher Cluster Management with OpenStack

resource "rancher2_cloud_credential" "openstack" {
  name        = "openstack-credential"
  description = "OpenStack cloud credential"

  openstack_credential_config {
    password = var.os_password
  }
}


resource "rancher2_machine_config_v2" "control_plane" {
  generate_name = "rke2-control-plane-"

  openstack_config {
    # Auth
    auth_url            = var.os_auth_url
    availability_zone   = var.os_availability_zone
    username            = var.os_username
    domain_name         = var.os_domain_name
    tenant_domain_name  = var.os_domain_name
    tenant_name         = var.os_project_name
    region              = var.os_region

    # VM
    flavor_name        = var.os_flavor_control_plane
    image_name         = var.os_image_name
    net_name           = var.os_network_name
    sec_groups         = var.os_sec_groups
    keypair_name       = var.os_keypair_name
    private_key_file   = local.private_key_base64
    boot_from_volume   = "true"
    volume_size        = var.os_volume_size
    volume_type        = var.os_volume_type 

    # Optional
    insecure = "true"
  }
}

resource "rancher2_machine_config_v2" "worker" {
  for_each = var.worker_pools

  generate_name = "rke2-${each.key}-"

  openstack_config {
    auth_url           = var.os_auth_url
    availability_zone  = var.os_availability_zone
    username           = var.os_username
    domain_name        = var.os_domain_name
    tenant_domain_name = var.os_domain_name
    tenant_name        = var.os_project_name
    region             = var.os_region

    flavor_name      = each.value.flavor_name

    image_name       = var.os_image_name
    net_name         = var.os_network_name
    sec_groups       = var.os_sec_groups
    keypair_name     = var.os_keypair_name
    private_key_file = local.private_key_base64
    boot_from_volume = "true"
    volume_size      = var.os_volume_size
    volume_type      = var.os_volume_type

    insecure = "true"
  }
}

resource "rancher2_cluster_v2" "rke2" {
  name               = var.cluster_name
  kubernetes_version = var.kubernetes_version

  local_auth_endpoint {
    enabled = false
  }

  rke_config {

    # --- Control Plane Pool ---
    machine_pools {
      name                         = "control-plane"
      cloud_credential_secret_name = rancher2_cloud_credential.openstack.id
      control_plane_role           = true
      etcd_role                    = true
      worker_role                  = true
      quantity                     = var.control_plane_count  
      drain_before_delete          = true

      machine_config {
        kind = rancher2_machine_config_v2.control_plane.kind
        name = rancher2_machine_config_v2.control_plane.name
      }
    }

    # --- Worker Pool ---
    dynamic "machine_pools" {
      for_each = var.worker_pools
      content {
        name                            = machine_pools.key
        cloud_credential_secret_name    = rancher2_cloud_credential.openstack.id
        control_plane_role              = false
        etcd_role                       = false
        worker_role                     = true
        drain_before_delete             = true
        quantity                        = machine_pools.value.quantity
        unhealthy_node_timeout_seconds  = machine_pools.value.unhealthy_node_timeout_seconds
        machine_labels                  = machine_pools.value.machine_labels
        annotations                     = machine_pools.value.machine_deployment_annotations

        dynamic "taints" {
          for_each = machine_pools.value.taints
          content {
            key    = taints.value.key
            value  = taints.value.value
            effect = taints.value.effect
          }
        }

        machine_config {
          kind = rancher2_machine_config_v2.worker[machine_pools.key].kind
          name = rancher2_machine_config_v2.worker[machine_pools.key].name
        }
      }
    }

    # --- Global K8s config ---
    machine_global_config = <<-EOF
      cni: calico
    EOF

  }

  timeouts {
    create = "30m"
    update = "30m"
    delete = "20m"
  }
}