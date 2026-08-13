# Rancher server
rancher_url   = "https://rancher-url.com"
rancher_token = "token-xxx:xxxxxxxxxxx"

# Cluster
cluster_name        = "rke2"
kubernetes_version  = "v1.31.14+rke2r1"
control_plane_count = 3

# OpenStack 
os_auth_url     = "https://keystone.api.domain/v3"
os_username     = "rancheruser"
os_password     = "ASDFGbvcxz"
os_domain_name  = "demodomain"
os_project_name = "demoproject"
os_region       = "demoregion"

os_private_key_path     = "./ssh-private-key.pem"
os_availability_zone    = "az1"
os_image_name           = "Ubuntu 24.04"
os_network_name         = "rke-network-demo"
os_keypair_name         = "demokey"
os_sec_groups           = "demo-sg"
os_flavor_control_plane = "4C-8G"
os_volume_size          = "30"
os_volume_type          = "demo-storage"

worker_pools = {
  "worker-pool-1" = {
    flavor_name = "4C-8G"   
    quantity    = 1
    unhealthy_node_timeout_seconds = 300
  }
  "worker-pool-2" = {
    flavor_name = "4C-8G"  
    quantity    = 1
    unhealthy_node_timeout_seconds = 300
    machine_labels = {
      "node-role"  = "env"
      "env"        = "production"
    }

    machine_deployment_annotations = {
      "cluster.provisioning.cattle.io/autoscaler-min-size" = "1"
      "cluster.provisioning.cattle.io/autoscaler-max-size" = "3"
    }
    taints = [
      {
        key    = "env"
        value  = "production"
        effect = "NoSchedule"
      }
    ]
  }
}
