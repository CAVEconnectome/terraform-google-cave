resource "google_sql_database_instance" "postgres" {
  name             = var.sql_instance_name
  region           = var.region
  project          = var.project_id
  database_version = var.postgres_version

  lifecycle {
    prevent_destroy = true
  }

  settings {
    tier            = "db-custom-${var.sql_instance_cpu}-${var.sql_instance_memory_gb * 1024}"
    disk_autoresize = false

    database_flags {
      name  = "maintenance_work_mem"
      value = "${var.sql_maintenance_work_mem_gb * 1024 * 1024}"
    }
    database_flags {
      name  = "temp_file_limit"
      value = "${var.sql_temp_file_limit_gb * 1024 * 1024}"
    }
    database_flags {
      name  = "work_mem"
      value = "${var.sql_work_mem_mb * 1024}"
    }
    database_flags {
      name  = "max_connections"
      value = tostring(var.sql_max_connections)
    }
  }
}

# Databases for the global services. CAVEdeployment named them with
# SQL_AUTH_DB_NAME and SQL_INFO_DB_NAME (often "authentication" and "infoservice").
resource "google_sql_database" "auth" {
  name     = var.auth_db_name
  project  = var.project_id
  instance = google_sql_database_instance.postgres.name
}

resource "google_sql_database" "info" {
  name     = var.info_db_name
  project  = var.project_id
  instance = google_sql_database_instance.postgres.name
}

locals {
  db_credentials = jsondecode(data.google_secret_manager_secret_version.postgres_credentials.secret_data)
}

resource "google_sql_user" "writer" {
  name     = local.db_credentials.username
  instance = google_sql_database_instance.postgres.name
  password = local.db_credentials.password
}

data "google_secret_manager_secret_version" "postgres_credentials" {
  project = data.google_project.project.number
  secret  = "${var.environment}-postgres-credentials"
  version = 1
}
