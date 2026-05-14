# GCP Compute - Managed Instance Group

resource "google_compute_instance_template" "this" {
  count        = local.is_gcp ? 1 : 0
  name_prefix  = "${var.project_name}-${var.environment}-"
  machine_type = local.resolved_instance_type
  region       = var.region

  disk {
    source_image = "projects/debian-cloud/global/images/family/debian-12"
    auto_delete  = true
    boot         = true
    disk_size_gb = var.disk_size_gb
    disk_type    = "pd-balanced"
  }

  network_interface {
    network    = var.network_id
    subnetwork = var.subnet_ids[0]
  }

  metadata = {
    enable-oslogin = "TRUE"
  }

  labels = {
    project     = var.project_name
    environment = var.environment
    managed_by  = "terraform"
  }

  service_account {
    scopes = ["cloud-platform"]
  }

  shielded_instance_config {
    enable_secure_boot = true
    enable_vtpm        = true
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_region_instance_group_manager" "this" {
  count              = local.is_gcp ? 1 : 0
  name               = "${var.project_name}-${var.environment}-mig"
  base_instance_name = "${var.project_name}-${var.environment}"
  region             = var.region

  version {
    instance_template = google_compute_instance_template.this[0].self_link_unique
  }

  target_size = var.desired_size

  named_port {
    name = "http"
    port = 8080
  }

  auto_healing_policies {
    health_check      = var.health_check_id
    initial_delay_sec = 300
  }

  update_policy {
    type                  = "PROACTIVE"
    minimal_action        = "REPLACE"
    max_surge_fixed       = 3
    max_unavailable_fixed = 0
  }
}

resource "google_compute_region_autoscaler" "this" {
  count  = local.is_gcp ? 1 : 0
  name   = "${var.project_name}-${var.environment}-autoscaler"
  region = var.region
  target = google_compute_region_instance_group_manager.this[0].id

  autoscaling_policy {
    min_replicas    = var.min_size
    max_replicas    = var.max_size
    cooldown_period = 300

    cpu_utilization {
      target = 0.7
    }
  }
}
