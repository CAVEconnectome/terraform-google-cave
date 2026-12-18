# Redis shared by the global services: auth caches permissions in it, and
# nglstate uses it too. CAVEdeployment created it as $REDIS_NAME
# (gcloud redis instances create --size=1 --network=$NETWORK_NAME).
resource "google_redis_instance" "redis" {
  name               = local.redis_name
  display_name       = local.redis_name
  tier               = "BASIC"
  memory_size_gb     = var.redis_memory_size_gb
  region             = var.region
  redis_version      = "REDIS_${var.redis_version}"
  project            = var.project_id
  authorized_network = google_compute_network.vpc.self_link

  # Evict least-recently-used keys when full, rather than failing writes: auth
  # and nglstate only cache here, so anything evicted is rebuilt on demand.
  redis_configs = {
    maxmemory-policy = "allkeys-lru"
    # 98% of the instance. Integer math first: size * 0.98 directly renders as
    # e.g. 2.9399999... for 3 GB, since 0.98 has no exact binary form.
    maxmemory-gb = tostring(floor(var.redis_memory_size_gb * 98) / 100)
  }

  labels = {
    project = var.environment
    owner   = var.owner
  }
}
