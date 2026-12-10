output "environment" {
  value = var.environment
}

output "owner" {
  value = var.owner
}

output "project_id" {
  value = var.project_id
}

output "region" {
  value = var.region
}


output "pcg_redis_host" {
  value       = google_redis_instance.pcg_redis.host
  description = "The ip of the pcg_redis host"
}

output "network_name" {
  value       = google_compute_network.vpc.name
  description = "The network name"
}

output "network_self_link" {
  value       = google_compute_network.vpc.self_link
  description = "The self_link of the network"
}

output "subnetwork_self_link" {
  value       = google_compute_subnetwork.subnet.self_link
  description = "The self_link of the sub-network"
}

output "sql_instance_name" {
  value       = var.sql_instance_name
  description = "The name of the SQL instance"
}

output "skeleton_cache_bucket_name" {
  value       = google_storage_bucket.skeleton_cache.name
  description = "Reusable GCS bucket name for SkeletonService cache"
}

output "skeleton_cache_cloudpath" {
  value       = local.skeleton_cache_cloudpath_final
  description = "Full gs:// cloud path where skeletons are stored (may include a path suffix)"
}

output "materialization_dump_bucket_name" {
  value       = google_storage_bucket.materialization_dump.name
  description = "Name of the materialization dump bucket (extracted from path, for IAM permissions and imports)"
}

output "materialization_upload_bucket_name" {
  value       = google_storage_bucket.materialization_upload.name
  description = "Name of the materialization upload bucket (extracted from path, for IAM permissions and imports)"
}

output "materialization_dump_bucket_path" {
  value       = var.materialization_dump_bucket_path != "" ? var.materialization_dump_bucket_path : local.materialization_dump_bucket_default
  description = "Full bucket path for materialization dumps (includes path suffix if provided, for Helm/config)"
}

output "materialization_upload_bucket_path" {
  value       = var.materialization_upload_bucket_path != "" ? var.materialization_upload_bucket_path : local.materialization_upload_bucket_default
  description = "Full bucket path for materialization uploads (includes path suffix if provided, for Helm/config)"
}

output "cave_diver_cache_bucket_name" {
  description = "CAVE Diver cache bucket, whether created here or supplied as an existing bucket; empty when disabled."
  value       = local.cave_diver_cache_enabled ? local.cave_diver_cache_bucket_name : ""
}

output "cave_diver_gcs_prefix" {
  description = "Normalized object prefix paired with the managed cache lifecycle rules."
  value       = local.cave_diver_cache_prefix
}

output "cave_diver_userdata_bucket_name" {
  description = "CAVE Diver userdata bucket (personal recipes), whether created here or supplied as an existing bucket; empty when disabled."
  value       = local.cave_diver_userdata_enabled ? local.cave_diver_userdata_bucket_name : ""
}

output "cave_diver_content_bucket_name" {
  description = "CAVE Diver dataset-content bucket, whether created here or supplied as an existing bucket; empty when disabled."
  value       = local.cave_diver_content_enabled ? local.cave_diver_content_bucket_name : ""
}

output "cave_diver_content_base_uri" {
  description = "Root gs:// URI for CAVE Diver recipes and feature-table content; empty when the content bucket is disabled."
  value       = local.cave_diver_content_enabled ? "gs://${local.cave_diver_content_bucket_name}/" : ""
}
