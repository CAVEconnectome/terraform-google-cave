# Indicate where to source the terraform module from.
# The URL used here is a shorthand for
# "tfr://registry.terraform.io/terraform-aws-modules/vpc/aws?version=5.8.1".
# Note the extra `/` after the protocol is required for the shorthand
# notation.

terraform { 
  source = {% if cookiecutter.local_modules_repo %}"../../../{{ cookiecutter.local_modules_repo }}/modules/local_infrastructure"{% else %}"tfr:///CAVEconnectome/cave/google//modules/local_infrastructure?version=0.17.1"{% endif %}
}

include "root" {
  path = find_in_parent_folders("root.hcl")
}

# Optional CAVE Diver storage ownership. Uncomment the create flags for new
# private buckets with generated names, or leave each flag false and provide
# cave_diver_{cache,userdata,content}_bucket_name in root.hcl to use existing
# buckets. The userdata bucket holds personal recipes and is never expired.
# inputs = {
#   cave_diver_create_cache_bucket    = true
#   cave_diver_create_userdata_bucket = true
#   cave_diver_create_content_bucket  = true
# }
