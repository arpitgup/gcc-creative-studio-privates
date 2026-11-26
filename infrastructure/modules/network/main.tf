# --- Existing Spoke VPC & Subnet (Pre-provisioned with Private Services Access peering) ---
data "google_compute_network" "vpc" {
  name    = var.existing_vpc_name
  project = var.project_id
}

data "google_compute_subnetwork" "cloud_run_subnet" {
  name    = var.existing_subnet_name
  project = var.project_id
  region  = var.region
}

# Commented out: Using existing pre-provisioned spoke VPC (project-gebu-demo-sandbox-spoke-vpc),
# subnetwork, firewall rules, and Private Services Access peering.
#
# # --- Custom VPC Network ---
# resource "google_compute_network" "vpc" {
#   name                    = "${var.resource_prefix}-${var.environment}-vpc"
#   project                 = var.project_id
#   auto_create_subnetworks = false
#   routing_mode            = "REGIONAL"
# }
#
# # --- Subnet for Cloud Run Direct VPC Egress ---
# resource "google_compute_subnetwork" "cloud_run_subnet" {
#   name          = "${var.resource_prefix}-${var.environment}-run-subnet"
#   project       = var.project_id
#   network       = google_compute_network.vpc.id
#   region        = var.region
#   ip_cidr_range = var.cloud_run_cidr
#
#   private_ip_google_access = true
# }
#
# # --- Private Services Access (Cloud SQL Peering) ---
# resource "google_compute_global_address" "private_service_access" {
#   name          = "${var.resource_prefix}-${var.environment}-psa-range"
#   project       = var.project_id
#   network       = google_compute_network.vpc.id
#   purpose       = "VPC_PEERING"
#   address_type  = "INTERNAL"
#   prefix_length = 24
# }
#
# resource "google_service_networking_connection" "private_vpc_connection" {
#   network                 = google_compute_network.vpc.id
#   service                 = "servicenetworking.googleapis.com"
#   reserved_peering_ranges = [google_compute_global_address.private_service_access.name]
# }
#
# # --- Baseline Firewall Rules ---
# resource "google_compute_firewall" "allow_internal_egress" {
#   name    = "${var.resource_prefix}-${var.environment}-allow-internal"
#   project = var.project_id
#   network = google_compute_network.vpc.id
#
#   allow {
#     protocol = "tcp"
#   }
#
#   allow {
#     protocol = "udp"
#   }
#
#   source_ranges = [var.cloud_run_cidr]
#   description   = "Allow Cloud Run internal subnet traffic to traverse the VPC"
#
#   log_config {
#     metadata = "INCLUDE_ALL_METADATA"
#   }
# }

