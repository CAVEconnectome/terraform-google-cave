# Bucket where nglstate (NeuroglancerJsonServer, via datastore-flex) stores the
# JSON body of each shortened state; Datastore keeps only the index entity.
#
# nglstate_bucket_path may point at a folder in the bucket (CAVEdeployment used
# paths like gs://nglstate/global), so the bucket name is taken from the path.
# When migrating, scripts/terragrunt_import.sh imports the existing bucket after
# checking its project and location, which cannot change in place.
locals {
  nglstate_bucket_default   = lower(replace("${var.project_id}-${var.environment}-nglstate", "_", "-"))
  nglstate_bucket_from_path = var.nglstate_bucket_path != "" ? regex("^gs://([^/]+)", var.nglstate_bucket_path)[0] : ""
  nglstate_bucket_name      = local.nglstate_bucket_from_path != "" ? local.nglstate_bucket_from_path : local.nglstate_bucket_default
  nglstate_bucket_path      = var.nglstate_bucket_path != "" ? var.nglstate_bucket_path : format("gs://%s", local.nglstate_bucket_name)
  nglstate_bucket_location  = var.nglstate_bucket_location != "" ? var.nglstate_bucket_location : var.region
}

resource "google_storage_bucket" "nglstate" {
  name     = local.nglstate_bucket_name
  project  = var.project_id
  location = local.nglstate_bucket_location

  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  labels = {
    environment = var.environment
    owner       = var.owner
    component   = "nglstate"
  }

  lifecycle {
    # Holds every shortened link (and, for a shared legacy bucket, other
    # deployments' links too).
    prevent_destroy = true
    # Applied when terraform creates the bucket; an imported bucket keeps its
    # access settings (other readers may depend on them) and its storage
    # policy (e.g. autoclass moving old links to colder storage).
    ignore_changes = [uniform_bucket_level_access, public_access_prevention, autoclass]
  }
}
