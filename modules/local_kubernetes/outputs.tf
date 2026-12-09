output "cave_diver_google_service_account_email" {
  description = "CAVE Diver Google ServiceAccount email when GCS is configured; null otherwise."
  value       = try(google_service_account.cave_diver[0].email, null)
}

output "cave_diver_kubernetes_service_account_name" {
  description = "CAVE Diver Kubernetes ServiceAccount name when GCS is configured; null otherwise."
  value       = local.cave_diver_storage_enabled ? var.cave_diver_kubernetes_service_account_name : null
}
