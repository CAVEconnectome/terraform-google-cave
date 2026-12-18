# Long-lived global infrastructure (VPC, Cloud SQL, DNS zone, Datastore).
# Adopt existing resources with ../scripts/terragrunt_import.sh before applying.

terraform {
  source = {% if cookiecutter.local_modules_repo %}"../../../{{ cookiecutter.local_modules_repo }}/modules/global_infrastructure"{% else %}"tfr:///CAVEconnectome/cave/google//modules/global_infrastructure?version=0.17.1"{% endif %}
}

include "root" {
  path = find_in_parent_folders("root.hcl")
}
