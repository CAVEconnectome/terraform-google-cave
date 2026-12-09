# Generated bootstrap Helmfile. You can edit or replace this file later.
repositories:
  - name: cave
    url: https://caveconnectome.github.io/cave-helm-charts/

# Copy this file to helmfile.yaml and add your own overrides next to the *.defaults.yaml files
# e.g. create materialize.yaml to override values in materialize.defaults.yaml

# TODO update this


releases:
  - name: edge
    namespace: default
    chart: cave/edge
    version: 0.3.0
    values:
      - ${cluster_values}
      # Optionally override edge values in edge.yaml
      # - edge.yaml

  - name: materialization-engine
    namespace: default
    chart: cave/materializationengine
    version: 5.36.0
    values:
      - ${cluster_values}
      - ${materialize_defaults}
      - materialize.yaml   # user override (schedules.json reference scaffolded by template)
      - ${annotation_defaults}
      - annotation.yaml    # optional user override
      - ${cloudsql_defaults}
      # - cloudsql.yaml      # optional user override
      # Ephemeral Ray platform (RBAC + RayJob pod-spec ConfigMap only; no Ray
      # cluster is created until the app submits a RayJob). enable_ray = false in
      # Terraform turns it off.
      - ${ray_defaults}
      # - ray.yaml           # optional user override

  - name: annotation-engine
    namespace: default
    chart: cave/annotationengine
    version: 4.41.5-r.1
    values:
      - ${cluster_values}
      - ${annotation_defaults}
      - annotation.yaml    # optional user override
      - ${cloudsql_defaults}
      # - cloudsql.yaml      # optional user override

  - name: pychunkedgraph
    namespace: default
    chart: cave/pychunkedgraph
    version: 2.20.0-r3
    values:
      - ${cluster_values}
      - ${pychunkedgraph_defaults}
      # - pychunkedgraph.yaml # optional user override

  - name: pcgl2cache
    namespace: default
    chart: cave/pcgl2cache
    version: 1.3.1-dev.4
    values:
      - ${cluster_values}
      - ${pcgl2cache_defaults}
      # - pcgl2cache.yaml    # optional user override

  - name: skeletoncache
    namespace: default
    chart: cave/skeletoncache
    version: 0.22.50-r1
    values:
      - ${cluster_values}
      - ${skeletoncache_defaults}
      # - skeletoncache.yaml  # optional user override

  # The cave-diver chart refuses to render without at least one datastack YAML
  # in caveDiver.deploymentConfig.files (the app would not start without one).
  # Ships disabled so a fresh deployment applies cleanly.
  - name: cave-diver
    installed: false       # flip to true once cave-diver.yaml.gotmpl below supplies the config
    namespace: ${cave_diver_namespace}
    chart: cave/cave-diver
    version: 0.1.0
    values:
      - ${cluster_values}
      - ${cave_diver_defaults}
      # Use .gotmpl for deployment config so it can call readFile:
      # - cave-diver.yaml.gotmpl

  # The dash chart has no default for dash.config and its configmap pipes that value
  # through `indent`, so the release cannot render until dash.yaml supplies a config
  # file and secretKey. Ships disabled so a fresh deployment applies cleanly.
  - name: dash
    installed: false       # flip to true once dash.yaml below is configured
    namespace: default
    chart: cave/dash
    version: 1.14.6
    values:
      - ${cluster_values}
      - ${dash_defaults}
      # - dash.yaml          # need to configure secretKey and python config file

  - name: authinfo
    namespace: default
    chart: cave/authinfo
    version: 0.1.0
    values:
      - ${cluster_values}
      # - authinfo.yaml      # must fill in supported datastacks

  - name: swaggerui
    namespace: default
    chart: cave/swaggerui
    version: 0.1.0
    values:
      - ${cluster_values}

  - name: catalog
    namespace: default
    chart: cave/catalog
    version: 0.1.0
    values:
      - ${cluster_values}
      - ${catalog_defaults}
      - ${cloudsql_defaults}
      # - catalog.yaml       # optional user override
  - name: landingpage
    namespace: default
    chart: cave/landingpage
    version: 0.1.0
    values:
      - ${cluster_values}
      - ${landingpage_defaults}
      # - landingpage.yaml   # optional user override (e.g. custom service list)
