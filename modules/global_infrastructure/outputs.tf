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

output "redis_host" {
  value       = google_redis_instance.redis.host
  description = "IP of the Redis instance shared by the global services"
}

output "auth_db_name" {
  value       = google_sql_database.auth.name
  description = "Cloud SQL database for the auth service"
}

output "info_db_name" {
  value       = google_sql_database.info.name
  description = "Cloud SQL database for the info service"
}

output "nglstate_bucket_name" {
  value       = local.nglstate_bucket_name
  description = "Bucket where nglstate stores state JSON"
}

output "nglstate_bucket_path" {
  value       = local.nglstate_bucket_path
  description = "Full gs:// path where nglstate stores state JSON (nglstate.bucketPath)"
}
