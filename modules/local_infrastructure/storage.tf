############################################################
# Storage resources (GCS buckets) - shared, reusable infra
############################################################

locals {
  skeleton_cache_bucket_default = lower(replace("${var.owner}-${var.environment}-skeleton-cache", "_", "-"))
  # Extract bucket from gs://bucket[/path...] if provided, else use default
  skeleton_cache_bucket_from_path = var.skeleton_cache_cloudpath != "" ? regex("^gs://([^/]+)", var.skeleton_cache_cloudpath)[0] : ""
  skeleton_cache_bucket_name      = local.skeleton_cache_bucket_from_path != "" ? local.skeleton_cache_bucket_from_path : local.skeleton_cache_bucket_default
  skeleton_cache_cloudpath_final  = var.skeleton_cache_cloudpath != "" ? var.skeleton_cache_cloudpath : format("gs://%s", local.skeleton_cache_bucket_name)

  # Materialization buckets with default naming
  materialization_dump_bucket_default   = lower(replace("${var.owner}-${var.environment}-materialization-dump", "_", "-"))
  materialization_upload_bucket_default = lower(replace("${var.owner}-${var.environment}-materialization-upload", "_", "-"))

  # Extract bucket name from path (remove path suffix if present) for Terraform resource and IAM
  # If variable contains a path (has /), extract just the bucket name part
  materialization_dump_bucket_path_raw   = var.materialization_dump_bucket_path != "" ? var.materialization_dump_bucket_path : local.materialization_dump_bucket_default
  materialization_upload_bucket_path_raw = var.materialization_upload_bucket_path != "" ? var.materialization_upload_bucket_path : local.materialization_upload_bucket_default

  # Extract bucket name (first part before /) for Terraform resources and IAM permissions
  materialization_dump_bucket_name   = length(split("/", local.materialization_dump_bucket_path_raw)) > 1 ? split("/", local.materialization_dump_bucket_path_raw)[0] : local.materialization_dump_bucket_path_raw
  materialization_upload_bucket_name = length(split("/", local.materialization_upload_bucket_path_raw)) > 1 ? split("/", local.materialization_upload_bucket_path_raw)[0] : local.materialization_upload_bucket_path_raw

  cave_diver_cache_bucket_default_raw = lower(replace(
    "${var.project_id}-${var.owner}-${var.environment}-cave-diver-cache",
    "/[^a-z0-9._-]/",
    "-",
  ))
  cave_diver_content_bucket_default_raw = lower(replace(
    "${var.project_id}-${var.owner}-${var.environment}-cave-diver-content",
    "/[^a-z0-9._-]/",
    "-",
  ))
  cave_diver_userdata_bucket_default_raw = lower(replace(
    "${var.project_id}-${var.owner}-${var.environment}-cave-diver-userdata",
    "/[^a-z0-9._-]/",
    "-",
  ))
  cave_diver_userdata_bucket_default = length(local.cave_diver_userdata_bucket_default_raw) <= 63 ? trim(local.cave_diver_userdata_bucket_default_raw, ".-") : format(
    "%s-%s",
    trim(substr(local.cave_diver_userdata_bucket_default_raw, 0, 56), ".-"),
    substr(sha1(local.cave_diver_userdata_bucket_default_raw), 0, 6),
  )
  cave_diver_userdata_bucket_name = var.cave_diver_userdata_bucket_name != "" ? var.cave_diver_userdata_bucket_name : local.cave_diver_userdata_bucket_default
  cave_diver_userdata_enabled = (
    var.cave_diver_create_userdata_bucket ||
    var.cave_diver_userdata_bucket_name != ""
  )
  cave_diver_cache_bucket_default = length(local.cave_diver_cache_bucket_default_raw) <= 63 ? trim(local.cave_diver_cache_bucket_default_raw, ".-") : format(
    "%s-%s",
    trim(substr(local.cave_diver_cache_bucket_default_raw, 0, 56), ".-"),
    substr(sha1(local.cave_diver_cache_bucket_default_raw), 0, 6),
  )
  cave_diver_content_bucket_default = length(local.cave_diver_content_bucket_default_raw) <= 63 ? trim(local.cave_diver_content_bucket_default_raw, ".-") : format(
    "%s-%s",
    trim(substr(local.cave_diver_content_bucket_default_raw, 0, 56), ".-"),
    substr(sha1(local.cave_diver_content_bucket_default_raw), 0, 6),
  )
  cave_diver_cache_bucket_name   = var.cave_diver_cache_bucket_name != "" ? var.cave_diver_cache_bucket_name : local.cave_diver_cache_bucket_default
  cave_diver_content_bucket_name = var.cave_diver_content_bucket_name != "" ? var.cave_diver_content_bucket_name : local.cave_diver_content_bucket_default
  cave_diver_cache_enabled = (
    var.cave_diver_create_cache_bucket ||
    var.cave_diver_cache_bucket_name != ""
  )
  cave_diver_content_enabled = (
    var.cave_diver_create_content_bucket ||
    var.cave_diver_content_bucket_name != ""
  )
  cave_diver_content_shares_cache = (
    local.cave_diver_cache_enabled &&
    local.cave_diver_content_enabled &&
    local.cave_diver_cache_bucket_name == local.cave_diver_content_bucket_name
  )
  cave_diver_cache_prefix = "${trim(var.cave_diver_gcs_prefix, "/")}/"
}

############################################################
# CAVE Diver cache + independently managed dataset content
############################################################

resource "google_storage_bucket" "cave_diver_cache" {
  count = var.cave_diver_create_cache_bucket ? 1 : 0

  name                        = local.cave_diver_cache_bucket_name
  project                     = var.project_id
  location                    = var.region
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = false

  dynamic "soft_delete_policy" {
    for_each = var.cave_diver_cache_soft_delete_retention_days == null ? [] : [var.cave_diver_cache_soft_delete_retention_days]
    content {
      retention_duration_seconds = soft_delete_policy.value * 86400
    }
  }

  lifecycle {
    precondition {
      condition     = var.cave_diver_cache_longlived_retention_days >= var.cave_diver_cache_default_retention_days
      error_message = "CAVE Diver long-lived cache retention must be at least the default retention."
    }
  }

  lifecycle_rule {
    condition {
      age            = var.cave_diver_cache_default_retention_days
      matches_prefix = ["${local.cave_diver_cache_prefix}default/"]
    }
    action {
      type = "Delete"
    }
  }

  lifecycle_rule {
    condition {
      age            = var.cave_diver_cache_longlived_retention_days
      matches_prefix = ["${local.cave_diver_cache_prefix}longlived/"]
    }
    action {
      type = "Delete"
    }
  }

  labels = {
    environment = var.environment
    owner       = var.owner
    component   = "cave-diver-cache"
  }
}

# Per-user files (personal recipes). Deliberately its own bucket with no
# lifecycle rules and the GCS default soft-delete window: these objects are the
# only copy of something a user made, and must never share the cache bucket's
# delete-after-N-days rules. Object versioning keeps overwritten recipes
# recoverable; the files are small, so the cost is negligible.
resource "google_storage_bucket" "cave_diver_userdata" {
  count = var.cave_diver_create_userdata_bucket ? 1 : 0

  name                        = local.cave_diver_userdata_bucket_name
  project                     = var.project_id
  location                    = var.region
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = false

  versioning {
    enabled = true
  }

  lifecycle {
    precondition {
      condition     = !local.cave_diver_cache_enabled || local.cave_diver_userdata_bucket_name != local.cave_diver_cache_bucket_name
      error_message = "The CAVE Diver userdata bucket must not be the cache bucket: the cache bucket deletes objects on a schedule."
    }
  }

  labels = {
    environment = var.environment
    owner       = var.owner
    component   = "cave-diver-userdata"
  }
}

# A deployment can deliberately use the cache bucket for content too. In that
# case one bucket resource is enough and the cache lifecycle remains safely
# scoped below <prefix>/{default,longlived}/; recipes/ survives.
resource "google_storage_bucket" "cave_diver_content" {
  count = var.cave_diver_create_content_bucket && !local.cave_diver_content_shares_cache ? 1 : 0

  name                        = local.cave_diver_content_bucket_name
  project                     = var.project_id
  location                    = var.region
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = false

  labels = {
    environment = var.environment
    owner       = var.owner
    component   = "cave-diver-content"
  }
}

resource "google_storage_bucket" "skeleton_cache" {
  name     = local.skeleton_cache_bucket_name
  project  = var.project_id
  location = var.region

  storage_class               = "REGIONAL"
  uniform_bucket_level_access = var.skeleton_cache_uniform_bucket_level_access
  # Public Access Prevention: omit when public read is enabled (Terraform treats null as "unset").
  # Some provider versions only accept "enforced"; leaving it unset inherits project/org policy.
  public_access_prevention = var.skeleton_cache_public_read ? null : "enforced"

  # Enable CORS needed by Neuroglancer when serving public data from this bucket.
  # Applied only when public read is enabled to avoid unexpected exposure.
  dynamic "cors" {
    for_each = var.skeleton_cache_public_read ? [1] : []
    content {
      origin          = ["*"]
      method          = ["GET", "HEAD"]
      response_header = ["Content-Type", "Range"]
      max_age_seconds = 3600
    }
  }

  labels = {
    environment = var.environment
    owner       = var.owner
    component   = "skeletoncache"
  }
}

# When enabled, grant public read to all objects in the bucket via IAM (additive grant).
resource "google_storage_bucket_iam_member" "skeleton_cache_public" {
  count  = var.skeleton_cache_public_read ? 1 : 0
  bucket = google_storage_bucket.skeleton_cache.name
  role   = "roles/storage.objectViewer"
  member = "allUsers"
}

############################################################
# Materialization buckets for PyChunkedGraph data dumps/uploads
############################################################

resource "google_storage_bucket" "materialization_dump" {
  # count = 1

  name     = local.materialization_dump_bucket_name
  project  = local.materialization_bucket_google_project
  location = var.region

  uniform_bucket_level_access = var.materialization_dump_bucket_uniform_bucket_level_access
  public_access_prevention    = var.materialization_dump_bucket_public_access_prevention #"enforced"

  labels = {
    environment = var.environment
    owner       = var.owner
    component   = "materialization-dump"
  }
}

resource "google_storage_bucket" "materialization_upload" {
  # count = 1

  name     = local.materialization_upload_bucket_name
  project  = local.materialization_bucket_google_project
  location = var.region

  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  labels = {
    environment = var.environment
    owner       = var.owner
    component   = "materialization-upload"
  }

  autoclass {
    enabled                = "true"
    terminal_storage_class = "NEARLINE"
  }

  cors {
    origin          = ["*"]
    method          = ["OPTIONS", "POST", "PUT"]
    response_header = ["Content-Type", "x-goog-resumable"]
    max_age_seconds = 3600
  }
}

############################################################
# IAM bindings for PostgreSQL service account on materialization dump bucket
############################################################

# These reference the bucket resource rather than the bucket name so that replacing the
# bucket also replaces the bindings. Bucket IAM lives on the bucket, so a replacement
# silently drops these grants while their IDs stay identical, leaving state claiming
# access the new bucket does not have.
resource "google_storage_bucket_iam_member" "postgres_materialization_dump_legacy_reader" {
  bucket = google_storage_bucket.materialization_dump.name
  role   = "roles/storage.legacyBucketReader"
  member = "serviceAccount:${google_sql_database_instance.postgres.service_account_email_address}"

  lifecycle {
    replace_triggered_by = [google_storage_bucket.materialization_dump.id]
  }
}

resource "google_storage_bucket_iam_member" "postgres_materialization_dump_object_admin" {
  bucket = google_storage_bucket.materialization_dump.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_sql_database_instance.postgres.service_account_email_address}"

  lifecycle {
    replace_triggered_by = [google_storage_bucket.materialization_dump.id]
  }
}

resource "google_storage_bucket_iam_member" "postgres_materialization_dump_object_viewer" {
  bucket = google_storage_bucket.materialization_dump.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_sql_database_instance.postgres.service_account_email_address}"

  lifecycle {
    replace_triggered_by = [google_storage_bucket.materialization_dump.id]
  }
}

############################################################
# IAM bindings for PostgreSQL service account on materialization upload bucket
############################################################

# The bulk upload loads processed CSVs with Cloud SQL imports, which read the file as
# the Cloud SQL instance's service account, not the caller's. Its transfer to
# production also exports staging tables into this bucket (under transfer/), which
# Cloud SQL writes as that account too, so it can also create objects here.
resource "google_storage_bucket_iam_member" "postgres_materialization_upload_legacy_reader" {
  bucket = google_storage_bucket.materialization_upload.name
  role   = "roles/storage.legacyBucketReader"
  member = "serviceAccount:${google_sql_database_instance.postgres.service_account_email_address}"

  lifecycle {
    replace_triggered_by = [google_storage_bucket.materialization_upload.id]
  }
}

resource "google_storage_bucket_iam_member" "postgres_materialization_upload_object_viewer" {
  bucket = google_storage_bucket.materialization_upload.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_sql_database_instance.postgres.service_account_email_address}"

  lifecycle {
    replace_triggered_by = [google_storage_bucket.materialization_upload.id]
  }
}

resource "google_storage_bucket_iam_member" "postgres_materialization_upload_object_creator" {
  bucket = google_storage_bucket.materialization_upload.name
  role   = "roles/storage.objectCreator"
  member = "serviceAccount:${google_sql_database_instance.postgres.service_account_email_address}"

  lifecycle {
    replace_triggered_by = [google_storage_bucket.materialization_upload.id]
  }
}
