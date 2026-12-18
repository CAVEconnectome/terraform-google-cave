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
  global_server     = "{{ cookiecutter.global_server }}"
  docker_registry   = "{{ cookiecutter.docker_registry }}"
  gcp_user_account  = "{{ cookiecutter.gcp_user_account }}"
  letsencrypt_email = "{{ cookiecutter.letsencrypt_email }}"
  sql_instance_name = "{{ cookiecutter.global_sql_instance_name }}"
  auth_db_name      = "{{ cookiecutter.auth_db_name }}"
  info_db_name      = "{{ cookiecutter.info_db_name }}"

  # Secret Manager secrets created by hand (see MIGRATION.md / QUICKSTART.md)
  cave_secret_name       = "{{ cookiecutter.cave_secret_name }}"
  auth_oauth_secret_name = "{{ cookiecutter.auth_oauth_secret_name }}"

  # helmfile reads static outputs (redis host, database names, nglstate
  # settings) straight from this state file
  helm_terraform_state_url = "gs://{{ cookiecutter.state_bucket }}/{{ cookiecutter.global_environment_name }}/static/default.tfstate"

  # dns variables
  dns_zone = "{{ cookiecutter.dns_zone }}"

  # Optional configurations - only included if values are provided
{%- if cookiecutter.vpc_name_override %}
  vpc_name_override = "{{ cookiecutter.vpc_name_override }}"
{%- endif %}
{%- if cookiecutter.redis_name_override %}
  redis_name_override = "{{ cookiecutter.redis_name_override }}"
{%- endif %}
{%- if cookiecutter.nglstate_bucket_path %}
  nglstate_bucket_path = "{{ cookiecutter.nglstate_bucket_path }}"
{%- endif %}

  # Bucket for the JSON bodies of shortened links. scripts/terragrunt_import.sh
  # imports an existing one and stops if its location differs from this.
  nglstate_bucket_location = "{{ cookiecutter.nglstate_bucket_location }}"

  # Datastore (Firestore in Datastore mode) that backs the nglstate link
  # shortener. When migrating, these must name the database and namespace your
  # existing links live in (JSON_DB_TABLE_NAME in the old environment file).
  # scripts/terragrunt_import.sh, run from static/, imports the database and
  # stops if the location here differs from the real one.
  datastore_database_name = "{{ cookiecutter.datastore_database_name }}"
  datastore_location_id   = "{{ cookiecutter.datastore_location }}"
  datastore_namespace     = "{{ cookiecutter.datastore_namespace }}"
}
