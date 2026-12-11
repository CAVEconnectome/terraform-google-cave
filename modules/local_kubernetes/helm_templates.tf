resource "local_file" "helm_values_cluster" {
  filename = "${var.helm_config_dir}/cluster.yaml"
  content = templatefile("${path.module}/templates/cluster.tpl", {
    terraform_state_url   = var.helm_terraform_state_url,
    project_id            = var.project_id,
    region                = var.region,
    zone                  = var.zone,
    domain_name           = var.domain_name,
    environment           = var.environment,
    cluster_prefix        = var.cluster_prefix,
    global_server         = var.global_server,
    cluster               = var.cluster_name,
    standard_pool_name    = var.standard_pool_name,
    lightweight_pool_name = var.lightweight_pool_name,
    mesh_pool_name        = var.mesh_pool_name,
    docker_registry       = var.docker_registry,
    data_project_id       = var.bigtable_google_project != "" ? var.bigtable_google_project : var.project_id,
    dns_entries           = [for _, v in var.dns_entries : v.domain_name]
  })
}

# Defaults values files generated into helm_config_dir (users can create override files next to these)
resource "local_file" "values_materialize" {
  filename = "${var.helm_config_dir}/materialize.defaults.yaml"
  content = templatefile("${path.module}/templates/materialize.tpl", {
    redis_host                         = var.mat_redis_host != "" ? var.mat_redis_host : var.pcg_redis_host,
    sql_project_id                     = local.sql_google_project,
    sql_instance_name                  = var.sql_instance_name,
    secrets_project_id                 = var.project_id,
    cave_secret_name                   = var.cave_secret_name,
    pycg_sa_secret                     = format("pycg-google-secret-%s-%s", var.cluster_prefix, terraform.workspace),
    materialization_upload_bucket_name = var.materialization_upload_bucket_path != "" ? var.materialization_upload_bucket_path : var.materialization_upload_bucket_name,
    materialization_dump_bucket_path   = var.materialization_dump_bucket_path != "" ? var.materialization_dump_bucket_path : var.materialization_dump_bucket_name
  })
  file_permission = "0644"
}

# Defaults for skeletoncache chart, sharing the Bigtable instance with PyChunkedGraph
resource "local_file" "values_skeletoncache" {
  filename = "${var.helm_config_dir}/skeletoncache.defaults.yaml"
  content = templatefile("${path.module}/templates/skeletoncache.tpl", {
    skeleton_sa_secret       = format("skeleton-google-secret-%s-%s", var.cluster_prefix, terraform.workspace),
    skeleton_cache_cloudpath = var.skeleton_cache_cloudpath,
    cluster_prefix           = var.cluster_prefix,
    redis_host               = var.mat_redis_host != "" ? var.mat_redis_host : var.pcg_redis_host,
    secrets_project_id       = var.project_id,
    cave_secret_name         = var.cave_secret_name
  })
  file_permission = "0644"
}

# Defaults for the ephemeral Ray platform. Rendered unconditionally so the file
# is always present for helmfile; ray.enabled gates whether the chart renders
# anything from it.
resource "local_file" "values_ray" {
  filename = "${var.helm_config_dir}/ray.defaults.yaml"
  content = templatefile("${path.module}/templates/ray.tpl", {
    ray_enabled        = var.enable_ray,
    ray_upload_enabled = var.enable_ray && var.enable_ray_upload,
    ray_namespace      = var.ray_namespace,
    ray_version        = var.ray_version,
    ray_sa_secret      = format("ray-google-secret-%s-%s", var.cluster_prefix, terraform.workspace),
    secrets_project_id = var.project_id,
    cave_secret_name   = var.cave_secret_name,
    sql_project_id     = local.sql_google_project,
    sql_instance_name  = var.sql_instance_name
  })
  file_permission = "0644"
}

# Defaults for the cave-diver chart. cave_diver.tf creates a dedicated GKE
# Workload Identity only when at least one gs:// source/cache is configured.
resource "local_file" "values_cave_diver" {
  filename = "${var.helm_config_dir}/cave-diver.defaults.yaml"
  content = templatefile("${path.module}/templates/cave-diver.tpl", {
    project_id           = var.project_id,
    service_account_name = local.cave_diver_storage_enabled ? var.cave_diver_kubernetes_service_account_name : "",
    gcs_enabled          = var.cave_diver_gcs_bucket != "",
    gcs_bucket           = var.cave_diver_gcs_bucket,
    userdata_bucket      = var.cave_diver_userdata_bucket,
    # Same normalisation as local_infrastructure (exactly one trailing slash),
    # so the app writes into the partitions the bucket lifecycle rules match
    # even when this module is given the prefix directly.
    gcs_prefix              = "${trim(var.cave_diver_gcs_prefix, "/")}/",
    content_base_uri        = var.cave_diver_content_base_uri,
    feature_tables_base_uri = var.cave_diver_feature_tables_base_uri,
    image_tag               = var.cave_diver_image_tag
  })
  file_permission = "0644"
}

resource "local_file" "values_annotation" {
  filename = "${var.helm_config_dir}/annotation.defaults.yaml"
  content = templatefile("${path.module}/templates/annotation.tpl", {
    redis_host         = var.mat_redis_host != "" ? var.mat_redis_host : var.pcg_redis_host,
    sql_project_id     = local.sql_google_project,
    secrets_project_id = var.project_id,
    cave_secret_name   = var.cave_secret_name
  })
  file_permission = "0644"
}

resource "local_file" "values_catalog" {
  filename = "${var.helm_config_dir}/catalog.defaults.yaml"
  content = templatefile("${path.module}/templates/catalog.tpl", {
    datastacks         = var.catalog_datastacks,
    secrets_project_id = var.project_id,
    catalog_sa_secret  = format("catalog-google-secret-%s-%s", var.cluster_prefix, terraform.workspace),
    cave_secret_name   = var.cave_secret_name
  })
  file_permission = "0644"
}

resource "local_file" "values_cloudsql" {
  filename = "${var.helm_config_dir}/cloudsql.defaults.yaml"
  content = templatefile("${path.module}/templates/cloudsql.tpl", {
    terraform_state_url  = var.helm_terraform_state_url,
    sql_project_id       = local.sql_google_project,
    secrets_project_id   = var.project_id,
    postgres_credentials = "${var.environment}-postgres-credentials",
    cloudsql_sa_secret   = format("cloudsql-google-secret-%s-%s", var.cluster_prefix, terraform.workspace)
  })
  file_permission = "0644"
}

resource "local_file" "values_dash" {
  filename = "${var.helm_config_dir}/dash.defaults.yaml"
  content = templatefile("${path.module}/templates/dash.tpl", {
    project_id = var.project_id
  })
  file_permission = "0644"
}

resource "local_file" "values_pcg" {
  filename = "${var.helm_config_dir}/pychunkedgraph.defaults.yaml"
  content = templatefile("${path.module}/templates/pychunkedgraph.tpl", {
    redis_host         = var.pcg_redis_host,
    mat_redis_host     = var.mat_redis_host != "" ? var.mat_redis_host : var.pcg_redis_host,
    project_id         = var.project_id,
    data_project_id    = var.bigtable_google_project != "" ? var.bigtable_google_project : var.project_id,
    bigtable_instance  = var.bigtable_instance_name,
    environment        = var.environment,
    domain_name        = var.domain_name,
    region             = var.region,
    zone               = var.zone,
    standard_pool_name = var.standard_pool_name,
    docker_registry    = var.docker_registry,
    secrets_project_id = var.project_id,
    pycg_sa_secret     = format("pycg-google-secret-%s-%s", var.cluster_prefix, terraform.workspace),
    cave_secret_name   = var.cave_secret_name
  })
  file_permission = "0644"
}

# Defaults for pcgl2cache (L2 cache) chart, sharing the Bigtable instance with PyChunkedGraph
resource "local_file" "values_pcgl2cache" {
  filename = "${var.helm_config_dir}/pcgl2cache.defaults.yaml"
  content = templatefile("${path.module}/templates/pcgl2cache.tpl", {
    cluster_prefix              = var.cluster_prefix,
    l2cache_worker_subscription = var.l2cache_worker_subscription,
    l2cache_high_trigger        = var.l2cache_high_priority_trigger_subscription,
    l2cache_low_trigger         = var.l2cache_low_priority_trigger_subscription,
    bigtable_instance           = var.bigtable_instance_name,
    pycg_sa_secret              = format("pycg-google-secret-%s-%s", var.cluster_prefix, terraform.workspace),
    secrets_project_id          = var.project_id,
    cave_secret_name            = var.cave_secret_name,
    # Same source and fallback as pychunkedgraph's limiter, so every service's
    # rate limits share one Redis and one bucket namespace.
    mat_redis_host = var.mat_redis_host != "" ? var.mat_redis_host : var.pcg_redis_host
  })
  file_permission = "0644"
}

# Defaults for the landing page chart. The service list is the chart default;
# this file supplies the per-environment title/heading.
resource "local_file" "values_landingpage" {
  filename = "${var.helm_config_dir}/landingpage.defaults.yaml"
  content = templatefile("${path.module}/templates/landingpage.tpl", {
    environment = var.environment
  })
  file_permission = "0644"
}

# Bootstrap helmfile example: write helmfile.yaml.example so users can copy/modify helmfile.yaml themselves.
resource "local_file" "bootstrap_helmfile_example" {
  filename = "${var.helm_config_dir}/helmfile.yaml.example"
  content = templatefile("${path.module}/templates/helmfile.tpl", {
    cluster_values          = "cluster.yaml",
    materialize_defaults    = "materialize.defaults.yaml",
    annotation_defaults     = "annotation.defaults.yaml",
    cloudsql_defaults       = "cloudsql.defaults.yaml",
    dash_defaults           = "dash.defaults.yaml",
    pychunkedgraph_defaults = "pychunkedgraph.defaults.yaml",
    pcgl2cache_defaults     = "pcgl2cache.defaults.yaml",
    skeletoncache_defaults  = "skeletoncache.defaults.yaml",
    catalog_defaults        = "catalog.defaults.yaml"
    landingpage_defaults    = "landingpage.defaults.yaml",
    ray_defaults            = "ray.defaults.yaml",
    cave_diver_defaults     = "cave-diver.defaults.yaml",
    cave_diver_namespace    = var.cave_diver_kubernetes_namespace
  })
  file_permission = "0644"
}

resource "local_file" "bootstrap_configure_script" {
  filename = "${var.helm_config_dir}/configure.sh"
  content = templatefile("${path.module}/templates/configure.sh.tpl", {
    project_id   = var.project_id,
    region       = var.region,
    zone         = var.zone,
    cluster_name = var.cluster_name,
    kube_context = format("gke_%s_%s_%s", var.project_id, var.zone, var.cluster_name)
  })
  file_permission = "0755"
}

resource "local_file" "cloudsql_proxy_script" {
  filename = "${var.helm_config_dir}/cloudsqlproxy.sh"
  content = templatefile("${path.module}/templates/cloudsqlproxy.sh.tpl", {
    project_id           = var.project_id,
    sql_project_id       = local.sql_google_project,
    region               = var.region,
    zone                 = var.zone,
    sql_instance_name    = var.sql_instance_name,
    postgres_credentials = "${var.environment}-postgres-credentials"
  })
  file_permission = "0755"
}
