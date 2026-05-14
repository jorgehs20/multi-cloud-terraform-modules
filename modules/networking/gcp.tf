# GCP Networking - VPC, Subnets, Firewall Rules

resource "google_compute_network" "this" {
  count                   = local.is_gcp ? 1 : 0
  name                    = "${var.project_name}-${var.environment}-vpc"
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
}

resource "google_compute_subnetwork" "this" {
  count                    = local.is_gcp ? var.subnet_count : 0
  name                     = "${var.project_name}-${var.environment}-subnet-${count.index}"
  ip_cidr_range            = local.subnet_cidrs[count.index]
  region                   = var.region
  network                  = google_compute_network.this[0].id
  private_ip_google_access = true

  log_config {
    aggregation_interval = "INTERVAL_5_SEC"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }
}

resource "google_compute_firewall" "allow_internal" {
  count   = local.is_gcp ? 1 : 0
  name    = "${var.project_name}-${var.environment}-allow-internal"
  network = google_compute_network.this[0].id

  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "udp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "icmp"
  }

  source_ranges = [var.vpc_cidr]
  priority      = 1000
}

resource "google_compute_firewall" "allow_health_checks" {
  count   = local.is_gcp ? 1 : 0
  name    = "${var.project_name}-${var.environment}-allow-health-checks"
  network = google_compute_network.this[0].id

  allow {
    protocol = "tcp"
    ports    = ["80", "443", "8080"]
  }

  # Google Cloud health check ranges
  source_ranges = ["130.211.0.0/22", "35.191.0.0/16"]
  target_tags   = ["allow-health-checks"]
  priority      = 900
}

resource "google_compute_firewall" "deny_all_ingress" {
  count   = local.is_gcp ? 1 : 0
  name    = "${var.project_name}-${var.environment}-deny-all-ingress"
  network = google_compute_network.this[0].id

  deny {
    protocol = "all"
  }

  source_ranges = ["0.0.0.0/0"]
  priority      = 65534
}

resource "google_compute_router" "this" {
  count   = local.is_gcp && var.enable_internet_access ? 1 : 0
  name    = "${var.project_name}-${var.environment}-router"
  region  = var.region
  network = google_compute_network.this[0].id
}

resource "google_compute_router_nat" "this" {
  count                              = local.is_gcp && var.enable_internet_access ? 1 : 0
  name                               = "${var.project_name}-${var.environment}-nat"
  router                             = google_compute_router.this[0].name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}
