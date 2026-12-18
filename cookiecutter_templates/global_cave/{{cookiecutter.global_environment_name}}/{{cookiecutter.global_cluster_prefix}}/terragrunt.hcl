terraform {
  source = {% if cookiecutter.local_modules_repo %}"../../../{{ cookiecutter.local_modules_repo }}/modules/global_cluster"{% else %}"tfr:///CAVEconnectome/cave/google//modules/global_cluster?version=0.17.1"{% endif %}
}

include "root" {
  path = find_in_parent_folders("root.hcl")
}

dependency "static" {
  config_path = "../static"
}

inputs = {
  network        = dependency.static.outputs.network_self_link
  subnetwork     = dependency.static.outputs.subnetwork_self_link
  cluster_prefix = "{{ cookiecutter.global_cluster_prefix }}"
  dns_entries = {
    "{{ cookiecutter.global_cluster_prefix }}" = {
      zone        = "{{ cookiecutter.dns_zone }}"
      domain_name = "{{ cookiecutter.global_cluster_prefix }}.{{ cookiecutter.domain_name }}"
    },
    # When migrating, remove this entry until {{ cookiecutter.global_cluster_prefix }}.{{ cookiecutter.domain_name }}
    # works, so the existing global keeps serving {{ cookiecutter.global_environment_name }}.{{ cookiecutter.domain_name }}.
    "{{ cookiecutter.global_environment_name }}" = {
      zone        = "{{ cookiecutter.dns_zone }}"
      domain_name = "{{ cookiecutter.global_environment_name }}.{{ cookiecutter.domain_name }}"
    }
  }
}
