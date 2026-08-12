# Infrastructure as Code (IaC) Guide for Rancher & RKE2 on OpenStack

Terraform configurations and deployment guides for provisioning, managing, scaling, and upgrading **RKE2 clusters on OpenStack through Rancher**.

Includes:
- RKE2 cluster provisioning
- Cluster Autoscaler deployment
- Rancher and RKE2 upgrades

---

## Table of Contents

1. [Prerequisites](#prerequisites)
   - [OpenStack Setup](#openstack-setup)
   - [Rancher API Token Setup](#rancher-api-token-setup)
2. [Project Structure](#project-structure)
3. [Provision RKE2 Cluster](#provision-rke2-cluster)
4. [Deploy Cluster Autoscaler](#deploy-cluster-autoscaler)
5. [Upgrade Rancher & RKE2](#upgrade-rancher--rke2)

---

## Prerequisites

### OpenStack Setup

Prepare the required OpenStack user, project role, keypair, network, subnet, security group, image, and flavor.

#### 1. Create OpenStack User

```bash
openstack user create --domain demo-domain --password-prompt rancheruser
```

#### 2. Assign Admin Role

```bash
openstack role add --project demo-project --user rancheruser admin
```

#### 3. Verify Permissions

Test instance creation with the Rancher OpenStack account:

```bash
openstack \
  --os-auth-url https://keystone.api.domain/v3 \
  --os-username rancheruser \
  --os-password 'YOUR_PASSWORD' \
  --os-project-name demo-project \
  --os-user-domain-name demo-domain \
  --os-project-domain-name demo-domain \
  server create \
  --flavor 2C-4G \
  --image 0de35560-e5a4-4828-afca-2c474ccb0564 \
  --network 25e100bf-4928-443f-b6cf-b6fbe5be5f0a \
  test-check-power
```

#### 4. Create SSH Keypair

```bash
openstack \
  --os-auth-url https://keystone.api.domain/v3 \
  --os-username rancheruser \
  --os-password 'YOUR_PASSWORD' \
  --os-project-name demo-project \
  --os-user-domain-name demo-domain \
  --os-project-domain-name demo-domain \
  keypair create \
  --public-key /home/ubuntu/demo.pub \
  demo
```

#### 5. Networking

Ensure routes, networks, subnets, security groups, and other required networking resources are configured.

---

### Rancher API Token Setup

Terraform requires a Rancher API token.

1. Log in to the **Rancher UI**.
2. Open **Account & API Keys**.
3. Click **Create API Key**.
4. Set a description, for example `iac-rke2`.
5. Select the required scope or **No Scope**.
6. Create the key.
7. Save the Bearer Token immediately.

> **Security:** Never commit Rancher tokens, OpenStack passwords, private keys, or other secrets to Git.

---

## Project Structure

```text
.
├── 01-cluster
│   ├── demo.pem
│   ├── locals.tf
│   ├── main.tf
│   ├── outputs.tf
│   ├── terraform.tfvars
│   └── variables.tf
└── 02-addons
    ├── helm
    │   └── cluster-autoscaler-values.yaml
    ├── locals.tf
    ├── main.tf
    ├── terraform.tfvars
    └── variables.tf
```

---

## Provision RKE2 Cluster

Terraform provisions the RKE2 cluster through Rancher using OpenStack as the infrastructure provider.

### Configuration

Update `01-cluster/terraform.tfvars` with your environment values.

```hcl
# Rancher
rancher_url   = "https://YOUR-RANCHER-URL"
rancher_token = "YOUR_RANCHER_TOKEN"

# Cluster
cluster_name        = "rke2"
kubernetes_version  = "v1.31.14+rke2r1"
control_plane_count = 3

# OpenStack
os_auth_url             = "https://keystone.api.domain/v3"
os_username             = "rancheruser"
os_password             = "YOUR_PASSWORD"
os_domain_name          = "demo-domain"
os_project_name         = "demo-project"
os_region               = "HCM1"
os_private_key_path     = "./demo.pem"
os_availability_zone    = "az1"
os_image_name           = "Ubuntu 24.04"
os_network_name         = "vnet-rke-demo"
os_keypair_name         = "demo"
os_sec_groups           = "demo-sg"
os_flavor_control_plane = "4C-8G"
os_volume_size          = "30"
os_volume_type          = "demo-storage"

worker_pools = {
  "worker-pool-1" = {
    flavor_name                    = "4C-8G"
    quantity                       = 1
    unhealthy_node_timeout_seconds = 300
  }

  "worker-pool-2" = {
    flavor_name                    = "4C-8G"
    quantity                       = 1
    unhealthy_node_timeout_seconds = 300

    machine_labels = {
      "node-role" = "env"
      "env"       = "production"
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
```

### Deployment

```bash
cd 01-cluster

terraform init
terraform plan
terraform apply -auto-approve
```

### Verification

**Rancher**
- Verify the Cloud Credential.
- Verify the RKE2 cluster under **Cluster Management**.

**OpenStack**
- Verify control-plane and worker instances are created and active.

**kubectl**

Download the kubeconfig from Rancher and check the nodes:

```bash
kubectl --kubeconfig rkedemo get nodes
```

---

## Deploy Cluster Autoscaler

Deploy Cluster Autoscaler to the RKE2 workload cluster using Terraform and Helm.

### Configuration

Update `02-addons/terraform.tfvars`:

```hcl
# Rancher
rancher_url   = "https://YOUR-RANCHER-URL"
rancher_token = "YOUR_RANCHER_TOKEN"

# Cluster
cluster_name = "rke2"

# Cluster Autoscaler
cluster_autoscaler_chart_version = "9.44.0"
cluster_autoscaler_values_file   = "./helm/cluster-autoscaler-values.yaml"
```

Customize:

```text
02-addons/helm/cluster-autoscaler-values.yaml
```

### Deployment

```bash
cd 02-addons

terraform init
terraform plan
terraform apply -auto-approve
```

### Verification

In Rancher:

- **Storage > Secrets:** verify `cluster-autoscaler-config`.
- **Apps > Installed Apps:** verify `cluster-autoscaler`.
- Namespace: `kube-system`.

---

## Upgrade Rancher & RKE2

> RKE2 versions supported by Rancher depend on the Rancher version. Check the Rancher support matrix before upgrading.

### Upgrade RKE2

Update the Kubernetes version in `01-cluster/terraform.tfvars`:

```hcl
kubernetes_version = "v1.32.13+rke2r1"
```

Apply the change:

```bash
cd 01-cluster

terraform plan
terraform apply
```

Verify:

```bash
kubectl get nodes
```

RKE2 upgrades are performed in place through Rancher; existing virtual machines are not recreated solely because of the Kubernetes version change.

---

### Upgrade Rancher

If the required RKE2 version is not supported by the current Rancher version, upgrade Rancher first.

Check the official Rancher version support matrix:

https://ranchermanager.docs.rancher.com/versions

Example `docker-compose.yml`:

```yaml
version: "3"

services:
  rancher:
    image: rancher/rancher:v2.13.3
    container_name: rancher
    restart: unless-stopped
    privileged: true
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - rancher_data:/var/lib/rancher
      - ./selfcerts:/etc/rancher/ssl

volumes:
  rancher_data:
```

Replace the image tag with the target Rancher version.

Restart Rancher:

```bash
docker compose down
docker compose up -d
```

Verify the version in:

**Rancher UI > About**

Then update `kubernetes_version` in `01-cluster/terraform.tfvars` and apply Terraform again.

Example:

```hcl
kubernetes_version = "v1.34.7+rke2r1"
```

or:

```hcl
kubernetes_version = "v1.35.4+rke2r1"
```

---

## Security Notes

Before pushing this repository to GitHub:

- Do not commit real Rancher API tokens.
- Do not commit OpenStack passwords.
- Do not commit private SSH keys such as `demo.pem`.
- Prefer environment variables or a secrets manager for sensitive values.
- Add sensitive files to `.gitignore`.

Example:

```gitignore
*.pem
*.key
*.tfstate
*.tfstate.*
.terraform/
terraform.tfvars
*.tfvars.json
```

Use a sanitized example file such as `terraform.tfvars.example` for configuration templates.
