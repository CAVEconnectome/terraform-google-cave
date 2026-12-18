remote_state {
  backend = "gcs"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    bucket = "{{ cookiecutter.state_bucket }}"
    prefix = "{{ cookiecutter.global_environment_name }}/${path_relative_to_include()}"
  }
}

inputs = {
  owner             = "{{ cookiecutter.owner }}"
  project_id        = "{{ cookiecutter.project_id }}"
  region            = "{{ cookiecutter.region }}"
  zone              = "{{ cookiecutter.zone }}"
  environment       = "{{ cookiecutter.global_environment_name }}"
  domain_name       = "{{ cookiecutter.domain_name }}"
  docker_registry   = "{{ cookiecutter.docker_registry }}"
  gcp_user_account  = "{{ cookiecutter.gcp_user_account }}"
  letsencrypt_email = "{{ cookiecutter.letsencrypt_email }}"
  sql_instance_name = "{{ cookiecutter.global_sql_instance_name }}"

  # dns variables
  dns_zone = "{{ cookiecutter.dns_zone }}"
{%- if cookiecutter.vpc_name_override %}
  vpc_name_override = "{{ cookiecutter.vpc_name_override }}"
{%- endif %}

  # Datastore (Firestore in Datastore mode) that backs the nglstate link
  # shortener. When migrating, these must name the database and namespace your
  # existing links live in (JSON_DB_TABLE_NAME in the old environment file).
  # scripts/terragrunt_import.sh, run from static/, imports the database and
  # stops if the location here differs from the real one.
  datastore_database_name = "{{ cookiecutter.datastore_database_name }}"
  datastore_location_id   = "{{ cookiecutter.datastore_location }}"
  datastore_namespace     = "{{ cookiecutter.datastore_namespace }}"
}
