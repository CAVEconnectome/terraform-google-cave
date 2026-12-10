# Generated values for CAVE Diver. Strings are JSON-encoded (valid YAML) so a
# value containing a quote, colon or backslash cannot break the file.
caveDiver:
%{ if image_tag != "" ~}
  tag: ${jsonencode(image_tag)}
%{ endif ~}
%{ if service_account_name != "" ~}
  serviceAccountName: ${jsonencode(service_account_name)}
%{ endif ~}
  gcs:
    enabled: ${gcs_enabled}
    bucket: ${jsonencode(gcs_bucket)}
    prefix: ${jsonencode(gcs_prefix)}
    project: ${jsonencode(project_id)}
%{ if userdata_bucket != "" ~}
  userdata:
    bucket: ${jsonencode(userdata_bucket)}
%{ endif ~}
%{ if content_base_uri != "" ~}
  contentBaseUri: ${jsonencode(content_base_uri)}
%{ endif ~}
%{ if feature_tables_base_uri != "" ~}
  featureTablesBaseUri: ${jsonencode(feature_tables_base_uri)}
%{ endif ~}
