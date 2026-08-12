# Rancher server
rancher_url   = "https://rancher-url.com"
rancher_token = "token-xxxx:xxxxxxxxx"

# Cluster
cluster_name        = "rke2"

# Helm: Cluster Autoscale
cluster_autoscaler_chart_version = "9.44.0"
cluster_autoscaler_values_file   = "./helm/cluster-autoscaler-values.yaml"
