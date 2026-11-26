# --- Source Repository Connection ---
resource "google_cloudbuildv2_repository" "source_repo" {
  provider          = google-beta
  name              = var.repo_name
  location          = var.region
  parent_connection = "projects/${var.project_id}/locations/${var.region}/connections/${var.repo_conn_name}"
  remote_uri        = "https://${var.repo_host}/${var.repo_owner}/${var.repo_name}.git"
}

# --- Cloud Build Trigger Service Account ---
# Commented out: Using pre-provisioned service account (local.service_account_email) which already holds the required roles.
# resource "google_service_account" "trigger_sa" {
#   account_id   = "${var.resource_prefix}-trig-sa"
#   display_name = "Cloud Build Trigger Service Account"
# }
#
# resource "google_project_iam_member" "run_developer" {
#   project = var.project_id
#   role    = "roles/run.developer"
#   member  = "serviceAccount:${google_service_account.trigger_sa.email}"
# }
#
# resource "google_service_account_iam_member" "backend_sa_user" {
#   service_account_id = module.compute.service_account_name
#   role               = "roles/iam.serviceAccountUser"
#   member             = "serviceAccount:${google_service_account.trigger_sa.email}"
# }
#
# resource "google_service_account_iam_member" "frontend_sa_user" {
#   service_account_id = google_service_account.frontend_run_sa.name
#   role               = "roles/iam.serviceAccountUser"
#   member             = "serviceAccount:${google_service_account.trigger_sa.email}"
# }
#
# resource "google_project_iam_member" "secret_accessor" {
#   project = var.project_id
#   role    = "roles/secretmanager.secretAccessor"
#   member  = "serviceAccount:${google_service_account.trigger_sa.email}"
# }
#
# resource "google_project_iam_member" "aiplatform_user" {
#   project = var.project_id
#   role    = "roles/aiplatform.user"
#   member  = "serviceAccount:${google_service_account.trigger_sa.email}"
# }
#
# resource "google_service_account_iam_member" "agent_sa_user" {
#   service_account_id = module.compute.agent_service_account_name
#   role               = "roles/iam.serviceAccountUser"
#   member             = "serviceAccount:${google_service_account.trigger_sa.email}"
# }
#
# resource "google_project_iam_member" "storage_admin" {
#   project = var.project_id
#   role    = "roles/storage.admin"
#   member  = "serviceAccount:${google_service_account.trigger_sa.email}"
# }
#
# resource "google_project_iam_member" "firebase_admin" {
#   project = var.project_id
#   role    = "roles/firebasehosting.admin"
#   member  = "serviceAccount:${google_service_account.trigger_sa.email}"
# }
#
# resource "google_project_iam_member" "ar_writer" {
#   project = var.project_id
#   role    = "roles/artifactregistry.writer"
#   member  = "serviceAccount:${google_service_account.trigger_sa.email}"
# }
#
# resource "google_project_iam_member" "logging_writer" {
#   project = var.project_id
#   role    = "roles/logging.logWriter"
#   member  = "serviceAccount:${google_service_account.trigger_sa.email}"
# }

# --- Frontend Trigger ---
resource "google_cloudbuild_trigger" "frontend_trigger" {
  name            = "${var.resource_prefix}-${var.environment}-frontend-trigger"
  location        = var.region
  service_account = local.service_account_id
  filename        = "frontend/cloudbuild-frontend.yaml"
  substitutions = {
    _GCP_PROJECT_ID  = var.project_id
    _GCP_REGION      = var.region
    _REPO_NAME       = module.artifact.repository_name
    _BACKEND_URL     = local.backend_url
    _FE_SERVICE_NAME = local.frontend_service_name
    _SERVICE_ACCOUNT = local.service_account_email
    _VPC_NETWORK     = module.network.network_name
    _VPC_SUBNET      = module.network.cloud_run_subnet_name
  }

  repository_event_config {
    repository = google_cloudbuildv2_repository.source_repo.id
    push {
      branch = "^${var.repo_branch_name}$"
    }
  }

  included_files = ["frontend/**"]
}

# --- Backend Trigger ---
resource "google_cloudbuild_trigger" "backend_trigger" {
  name            = "${module.compute.service_name}-trigger"
  location        = var.region
  service_account = local.service_account_id
  filename        = "backend/cloudbuild.yaml"
  substitutions = {
    _GCP_PROJECT_ID   = var.project_id
    _GCP_REGION       = var.region
    _REPO_NAME        = module.artifact.repository_name
    _SERVICE_NAME     = module.compute.service_name
    _SERVICE_ACCOUNT  = local.service_account_email
    _VPC_NETWORK      = module.network.network_name
    _VPC_SUBNET       = module.network.cloud_run_subnet_name
    _DOCKER_IMAGE_URL = "${var.region}-docker.pkg.dev/${var.project_id}/${module.artifact.repository_name}/${var.backend_image_name}"
  }

  repository_event_config {
    repository = google_cloudbuildv2_repository.source_repo.id
    push {
      branch = "^${var.repo_branch_name}$"
    }
  }

  included_files = ["backend/**"]
}
