terraform {
  source = {% if cookiecutter.local_modules_repo %}"../../../../{{ cookiecutter.local_modules_repo }}/modules/local_kubernetes"{% else %}"tfr:///CAVEconnectome/cave/google//modules/local_kubernetes?version=0.15.0"{% endif %}
}

include "root" {
  path = find_in_parent_folders("root.hcl")
}

dependency "static" {
  config_path = "../../static"
}

dependency "cluster" {
  config_path = ".."
}

inputs = {
  cluster_prefix        = "{{ cookiecutter.local_cluster_prefix }}"
  cluster_name          = dependency.cluster.outputs.cluster_name
  cluster_location      = dependency.cluster.outputs.cluster_location
  cluster_ip            = dependency.cluster.outputs.cluster_ip
  standard_pool_name    = dependency.cluster.outputs.standard_pool_name
  lightweight_pool_name = dependency.cluster.outputs.lightweight_pool_name
  mesh_pool_name        = dependency.cluster.outputs.mesh_pool_name
  core_pool_name        = dependency.cluster.outputs.core_pool_name
  pcg_redis_host        = dependency.static.outputs.pcg_redis_host
  skeleton_cache_cloudpath           = dependency.static.outputs.skeleton_cache_cloudpath
  materialization_dump_bucket_name   = dependency.static.outputs.materialization_dump_bucket_name
  materialization_upload_bucket_name = dependency.static.outputs.materialization_upload_bucket_name
  dns_entries = dependency.cluster.outputs.dns_entries
  helm_config_dir = "${dirname(get_terragrunt_dir())}/helmfile"
  workload_identity_gsa_email = dependency.cluster.outputs.workload_identity_service_account_email
  mat_redis_host = dependency.cluster.outputs.mat_redis_host
  # pcgl2cache worker subscriptions (single source of truth: local_cluster pubsub)
  l2cache_worker_subscription                = dependency.cluster.outputs.l2cache_worker_subscription
  l2cache_high_priority_trigger_subscription = dependency.cluster.outputs.l2cache_high_priority_trigger_subscription
  l2cache_low_priority_trigger_subscription  = dependency.cluster.outputs.l2cache_low_priority_trigger_subscription

  # CAVE Diver storage is owned/resolved by the long-lived static layer. Empty
  # outputs keep the corresponding feature disabled. Keep deployment YAML in
  # the helmfile tree and load it with cave-diver.yaml.gotmpl + readFile.
  cave_diver_gcs_bucket              = dependency.static.outputs.cave_diver_cache_bucket_name
  cave_diver_gcs_prefix              = dependency.static.outputs.cave_diver_gcs_prefix
  cave_diver_userdata_bucket         = dependency.static.outputs.cave_diver_userdata_bucket_name
  cave_diver_content_base_uri        = dependency.static.outputs.cave_diver_content_base_uri
  cave_diver_feature_tables_base_uri = dependency.static.outputs.cave_diver_content_base_uri
}
