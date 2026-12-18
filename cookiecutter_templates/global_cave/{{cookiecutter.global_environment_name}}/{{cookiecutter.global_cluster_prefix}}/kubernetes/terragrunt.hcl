terraform {
  source = {% if cookiecutter.local_modules_repo %}"../../../../{{ cookiecutter.local_modules_repo }}/modules/global_kubernetes"{% else %}"tfr:///CAVEconnectome/cave/google//modules/global_kubernetes?version=0.17.1"{% endif %}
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
  cluster_prefix       = "{{ cookiecutter.global_cluster_prefix }}"
  cluster_name         = dependency.cluster.outputs.cluster_name
  cluster_location     = dependency.cluster.outputs.cluster_location
  cluster_ip           = dependency.cluster.outputs.cluster_ip
  standard_pool_name   = dependency.cluster.outputs.pool_name
  dns_entries          = dependency.cluster.outputs.dns_entries
  network              = dependency.static.outputs.network_self_link
  subnetwork           = dependency.static.outputs.subnetwork_self_link
  nglstate_bucket_name = dependency.static.outputs.nglstate_bucket_name
  helm_config_dir      = "${dirname(get_terragrunt_dir())}/helmfile"
}
