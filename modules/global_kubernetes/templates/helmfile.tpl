repositories:
  - name: cave
    url: https://caveconnectome.github.io/cave-helm-charts/

# Copy this file to helmfile.yaml and add your own overrides next to the *.defaults.yaml files.
# These are the services a CAVEdeployment global ran, keyed by ingress path:
#   /auth, /sticky_auth  auth
#   /info                infoservice
#   /schema              emannotationschemas
#   /nglstate            nglstate
#   /auth_info           authinfo
#   /swaggerui           swaggerui

releases:
  - name: auth
    namespace: default
    chart: cave/auth
    version: 2.30.3-r.1
    values:
      - ${cluster_values}
      - ${cloudsql_defaults}
      - auth.defaults.yaml
      # - auth.yaml          # optional user override (defaultAdmins, replicas, tag)

  - name: infoservice
    namespace: default
    chart: cave/infoservice
    version: 0.1.1-r.1
    values:
      - ${cluster_values}
      - ${cloudsql_defaults}
      - infoservice.defaults.yaml
      # - infoservice.yaml   # optional user override (defaultNeuroglancerUrl, replicas, tag)

  - name: emannotationschemas
    namespace: default
    chart: cave/emannotationschemas
    version: 5.26.4-r.1
    values:
      - ${cluster_values}
      # - emannotationschemas.yaml  # optional user override (replicas, tag)

  - name: nglstate
    namespace: default
    chart: cave/nglstate
    version: 0.7.0
    values:
      - ${cluster_values}
      - nglstate.defaults.yaml
      # - nglstate.yaml      # optional user override (replicas, resources, tag)

  - name: authinfo
    namespace: default
    chart: cave/authinfo
    version: 0.2.1-r.1
    values:
      - ${cluster_values}
      # - authinfo.yaml      # optional: authinfo.supportedDatastacks

  - name: swaggerui
    namespace: default
    chart: cave/swaggerui
    version: 0.1.0
    values:
      - ${cluster_values}
