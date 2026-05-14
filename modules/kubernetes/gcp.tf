# GCP Kubernetes - GKE Cluster

resource "google_container_cluster" "this" {
  count    = local.is_gcp ? 1 : 0
  name     = "${var.project_name}-${var.environment}"
  location = var.region

  network    = var.network_id
  subnetwork = var.subnet_ids[0]

  # We use a separately managed node pool
  remove_default_node_pool = true
  initial_node_count       = 1

  min_master_version = var.cluster_version

  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = !var.enable_public_access
    master_ipv4_cidr_block  = "172.16.0.0/28"
  }

  master_auth {
    client_certificate_config {
      issue_client_certificate = false
    }
  }

  workload_identity_config {
    workload_pool = "${var.gcp_project_id}.svc.id.goog"
  }

  network_policy {
    enabled  = true
    provider = "CALICO"
  }

  release_channel {
    channel = "REGULAR"
  }

  resource_labels = {
    project     = var.project_name
    environment = var.environment
    managed_by  = "terraform"
  }
}

resource "google_container_node_pool" "primary" {
  count      = local.is_gcp ? 1 : 0
  name       = "${var.project_name}-${var.environment}-pool"
  location   = var.region
  cluster    = google_container_cluster.this[0].name
  node_count = var.node_count

  autoscaling {
    min_node_count = var.node_min_count
    max_node_count = var.node_max_count
  }

  node_config {
    machine_type = local.resolved_node_type
    disk_size_gb = var.node_disk_size_gb
    disk_type    = "pd-balanced"

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]

    metadata = {
      disable-legacy-endpoints = "true"
    }

    shielded_instance_config {
      enable_secure_boot = true
    }

    labels = {
      project     = var.project_name
      environment = var.environment
    }
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }
}
