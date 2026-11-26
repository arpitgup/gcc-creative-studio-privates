output "network_id" {
  description = "The fully qualified ID of the VPC network."
  value       = data.google_compute_network.vpc.id
}

output "network_name" {
  description = "The simple name of the VPC network."
  value       = data.google_compute_network.vpc.name
}

output "cloud_run_subnet_name" {
  description = "The name of the subnet allocated for Cloud Run Direct VPC Egress."
  value       = data.google_compute_subnetwork.cloud_run_subnet.name
}

# Architectural Guardrail: Private Services Access peering is already established on the spoke VPC.
output "peering_completed" {
  description = "Dependency trigger string confirming Private Services Access peering is active."
  value       = data.google_compute_network.vpc.id
}