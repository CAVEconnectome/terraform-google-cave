variable "environment" {
  description = "environment name to identify resources"
}

variable "region" {
  description = "region"
}

variable "project_id" {
  description = "google project id"
}

variable "owner" {
  type        = string
  description = "added as label to resources, convenient to filter costs based on labels"
  default     = "na"
}

variable "sql_instance_name" {
  description = "Name of the SQL instance"
  type        = string
}

variable "postgres_version" {
  description = "PostgreSQL version for the SQL instance (e.g., POSTGRES_13, POSTGRES_14)"
  type        = string
  default     = "POSTGRES_18"
}

variable "dns_zone" {
  description = "The name of the DNS managed zone"
  type        = string
}

variable "domain_name" {
  description = "The DNS name associated with this managed zone"
  type        = string
}

variable "pcg_redis_name_override" {
  description = "Override for the PCG Redis name"
  type        = string
  default     = ""
}

variable "vpc_name_override" {
  description = "Override for the VPC name"
  type        = string
  default     = ""
}

locals {
  pcg_redis_name = var.pcg_redis_name_override != "" ? var.pcg_redis_name_override : "${var.owner}-${var.environment}-pcg-redis"
  vpc_name       = var.vpc_name_override != "" ? var.vpc_name_override : "${var.owner}-${var.environment}-vpc"
}

variable "sql_instance_cpu" {
  description = "Number of CPUs for the SQL instance"
  default     = 4
}

variable "sql_instance_memory_gb" {
  description = "Amount of memory for the SQL instance in gb"
  default     = 16
}

variable "sql_temp_file_limit_gb" {
  description = "Temporary file size limit in gigabytes"
  type        = number
  default     = 100
}

variable "sql_maintenance_work_mem_gb" {
  description = "Maximum amount of memory to be used for maintenance operations in gigabytes"
  type        = number
  default     = 2
}

variable "max_parallel_maintenance_workers" {
  description = "Maximum number of maintenance workers that can be run in parallel"
  type        = number
  default     = 2
}

variable "temp_file_limit" {
  description = "Temporary file size limit in kilobytes"
  type        = number
  default     = 104857600
}

variable "work_mem" {
  description = "Amount of memory to be used by internal sort operations and hash tables in kilobytes"
  type        = number
  default     = 64000
}

variable "sql_work_mem_mb" {
  description = "Amount of memory to be used by internal sort operations and hash tables in megabytes"
  type        = number
  default     = 64
}

variable "pcg_redis_memory_size_gb" {
  type        = number
  default     = 1
  description = "redis instance size"
}

variable "redis_version" {
  type        = string
  default     = "7_2"
  description = "redis version"
}

variable "sql_max_connections" {
  description = "Maximum number of Postgres connections (max_connections database flag)"
  type        = number
  default     = 20000
}

variable "skeleton_cache_cloudpath" {
  description = "Optional gs:// cloud path where skeletons are stored (e.g., gs://bucket/path). If empty, a default bucket is created and used (gs://<bucket>)."
  type        = string
  default     = ""
}

variable "skeleton_cache_public_read" {
  description = "Enable public read (allUsers) for the Skeleton Cache bucket."
  type        = bool
  default     = false
}

variable "datastore_database_name" {
  description = "Firestore database (in Datastore mode) that backs the nglstate link shortener. NeuroglancerJsonServer only reads the project's \"(default)\" database, so change this only if the server learns to use a named one."
  type        = string
  default     = "(default)"
}

variable "datastore_location_id" {
  description = "Location of the Datastore database: a region such as us-east1, or a multi-region such as nam5. Blank uses var.region. It cannot change after creation, so when adopting an existing database it must match that database's location or Terraform plans a replacement."
  type        = string
  default     = ""
}

variable "datastore_namespace" {
  description = "Datastore namespace that holds the shortened neuroglancer states. It is passed to the nglstate chart as nglstate.jsonDbTableName (JSON_DB_TABLE_NAME in CAVEdeployment environment files)."
  type        = string
  default     = "neuroglancerjsondb"
}
