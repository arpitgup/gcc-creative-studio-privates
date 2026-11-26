variable "project_id" {
  type        = string
  description = "The customer's Google Cloud project ID."
}

variable "region" {
  type        = string
  description = "The primary GCP region for network subnets."
}

variable "resource_prefix" {
  type        = string
  description = "Standard naming prefix assigned to the customer deployment."
}

variable "environment" {
  type        = string
  description = "Deployment environment identifier (e.g., 'dev', 'stg', 'prd')."
}

variable "cloud_run_cidr" {
  type        = string
  description = "Dedicated CIDR range for Cloud Run Direct VPC egress (minimum /28 recommended)."
  default     = "10.0.0.0/26"
}

variable "existing_vpc_name" {
  type        = string
  description = "Name of the existing pre-provisioned VPC network."
  default     = "project-gebu-demo-sandbox-spoke-vpc"
}

variable "existing_subnet_name" {
  type        = string
  description = "Name of the existing subnetwork inside the spoke VPC for Cloud Run Direct VPC egress."
  default     = "project-gebu-demo-sandbox-spoke-02-vpc"
}
