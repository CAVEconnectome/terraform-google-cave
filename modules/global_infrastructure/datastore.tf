# Firestore database in Datastore mode that backs the nglstate link shortener
# (NeuroglancerJsonServer). The server writes each shortened state as an
# "ngl_json" entity in the namespace var.datastore_namespace, which the nglstate
# chart passes in as JSON_DB_TABLE_NAME.
#
# A Datastore namespace is not a cloud resource: it exists as soon as the first
# entity is written to it. So only the database is managed here, and the
# namespace is carried through as an output for the nglstate helm values.
#
# CAVEdeployment set this database up by hand. To adopt an existing one, run
# scripts/terragrunt_import.sh from static/: it checks the database's real
# location first, because location_id cannot change in place.

locals {
  datastore_location_id = var.datastore_location_id != "" ? var.datastore_location_id : var.region
}

resource "google_firestore_database" "datastore" {
  project     = var.project_id
  name        = var.datastore_database_name
  location_id = local.datastore_location_id
  type        = "DATASTORE_MODE"

  # Keep every shortened link if this module is ever destroyed: the database
  # is only dropped from Terraform state, not deleted.
  deletion_policy = "ABANDON"
}
