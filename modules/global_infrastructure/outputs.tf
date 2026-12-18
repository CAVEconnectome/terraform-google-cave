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

output "datastore_project_id" {
  value       = google_firestore_database.datastore.project
  description = "Project that holds the Datastore database used by nglstate (nglstate PROJECT_ID)"
}

output "datastore_database_name" {
  value       = google_firestore_database.datastore.name
  description = "Firestore database (Datastore mode) used by nglstate"
}

output "datastore_location_id" {
  value       = google_firestore_database.datastore.location_id
  description = "Location of the Datastore database"
}

output "datastore_namespace" {
  value       = var.datastore_namespace
  description = "Datastore namespace for shortened neuroglancer states (nglstate.jsonDbTableName)"
}
