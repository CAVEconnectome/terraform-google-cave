# CAVE Diver's GKE Workload Identity and bucket-scoped IAM.
#
# Request traffic uses each logged-in user's CAVE token, so this identity has
# no CAVE secret and no access to Bigtable, Pub/Sub, or Cloud SQL. It exists
# only when at least one GCS-backed feature is configured. No service-account
# key is created or stored in Secret Manager.

locals {
  cave_diver_gsa_account_id_raw = lower(replace(
    "cave-diver-${var.cluster_prefix}-${terraform.workspace}",
    "/[^a-z0-9-]/",
    "-",
  ))
  cave_diver_gsa_account_id = length(local.cave_diver_gsa_account_id_raw) <= 30 ? trim(local.cave_diver_gsa_account_id_raw, "-") : format(
    "%s-%s",
    trim(substr(local.cave_diver_gsa_account_id_raw, 0, 23), "-"),
    substr(sha1(local.cave_diver_gsa_account_id_raw), 0, 6),
  )
  cave_diver_content_bucket        = can(regex("^gs://([^/]+)", var.cave_diver_content_base_uri)) ? regex("^gs://([^/]+)", var.cave_diver_content_base_uri)[0] : ""
  cave_diver_feature_tables_bucket = can(regex("^gs://([^/]+)", var.cave_diver_feature_tables_base_uri)) ? regex("^gs://([^/]+)", var.cave_diver_feature_tables_base_uri)[0] : ""

  # The cache bucket gets objectUser below, which already includes reads. Keep
  # it out of the viewer set if a deployment uses one bucket for everything.
  cave_diver_read_buckets = setsubtract(
    toset(compact([
      local.cave_diver_content_bucket,
      local.cave_diver_feature_tables_bucket,
    ])),
    toset(compact([var.cave_diver_gcs_bucket, var.cave_diver_userdata_bucket])),
  )
  # Buckets the service writes to: the cache, and per-user files. One grant
  # per distinct bucket if a deployment points both at the same one.
  cave_diver_write_buckets = toset(compact([
    var.cave_diver_gcs_bucket,
    var.cave_diver_userdata_bucket,
  ]))
  cave_diver_storage_enabled = (
    length(local.cave_diver_write_buckets) > 0 ||
    length(local.cave_diver_read_buckets) > 0
  )
  cave_diver_ksa_member = format(
    "serviceAccount:%s.svc.id.goog[%s/%s]",
    var.project_id,
    var.cave_diver_kubernetes_namespace,
    var.cave_diver_kubernetes_service_account_name,
  )
}

resource "google_service_account" "cave_diver" {
  count = local.cave_diver_storage_enabled ? 1 : 0

  account_id   = local.cave_diver_gsa_account_id
  display_name = "CAVE Diver ${var.cluster_prefix} ${terraform.workspace}"
}

resource "kubernetes_service_account_v1" "cave_diver" {
  count = local.cave_diver_storage_enabled ? 1 : 0

  metadata {
    name      = var.cave_diver_kubernetes_service_account_name
    namespace = var.cave_diver_kubernetes_namespace
    annotations = {
      "iam.gke.io/gcp-service-account" = google_service_account.cave_diver[0].email
    }
  }

  automount_service_account_token = true
  depends_on                      = [data.google_container_cluster.cluster]
}

# Additive member (not authoritative binding): this must not evict any other
# Kubernetes identities that are allowed to impersonate the GSA.
resource "google_service_account_iam_member" "cave_diver_workload_identity" {
  count = local.cave_diver_storage_enabled ? 1 : 0

  service_account_id = google_service_account.cave_diver[0].name
  role               = "roles/iam.workloadIdentityUser"
  member             = local.cave_diver_ksa_member
}

# objectUser covers cache reads/writes and personal-recipe saves/deletes
# without granting bucket administration.
resource "google_storage_bucket_iam_member" "cave_diver_object_user" {
  for_each = local.cave_diver_write_buckets

  bucket = each.value
  role   = "roles/storage.objectUser"
  member = "serviceAccount:${google_service_account.cave_diver[0].email}"
}

# Dataset recipe and feature-table catalogs are read-only. A bucket shared
# with the cache is excluded because objectUser already contains viewer rights.
resource "google_storage_bucket_iam_member" "cave_diver_content_viewer" {
  for_each = local.cave_diver_read_buckets

  bucket = each.value
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.cave_diver[0].email}"
}
