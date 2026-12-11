# terraform-google-cave
A repository to store terraform modules for setting up infrastructure as code for CAVE in google cloud

# setup
1. Install terraform and terragrunt
   mac:  install homebrew
         brew install terraform terragrunt
2. Install helm and helmfile
   mac: install homebrew
        brew install helm helmfile

3. set up environment(s) using the cookiecutter templates (see cookiecutter_templates/README.md)

4. make sure you can login to your google account, and you have a google project set up with the following permissions on your account. 

service account user
kubernetes administrator

5. This assumes you have set up bigtable and ingested some data into a table seperately.  This is currently managed by a seperate process documented and outlined in seung-lab/CAVEpipelines.  If you need to read more about how to format your segmentation result to be ingested look at thie markdown file [TODO: ADD LINK]

6. create a new environment in environments folder. Follow pattern found in example_environment.  Fill in values in the terraform.tfvars folder. 

Navigate to your environment folder with a terminal.

::
   terraform init

if this is a production environemnt, we reccomend setting up blue/green workspaces, so you can spin up a new workspace with no downtime when there are significant changes to the infrastructure beyond upgrading microservice versions. 

::
   terraform plan

If you have an existing deployment of CAVE that you would like to start managing with CAVE you will see a lot of resources being created here. To fix this you need to follow the instructions under the Migration section below. 

## How this repo fits with Helm charts

These Terraform modules are designed to be used alongside the Helm charts in the companion repository:

- Helm charts: https://github.com/CAVEconnectome/cave-helm-charts

High level workflow:
- Terragrunt orchestrates Terraform to provision and configure all infrastructure outside Kubernetes (SQL, Redis, networks, Pub/Sub, buckets, credentials, etc.).
- The Terraform modules render configuration values files/templates that feed into Helm/Helmfile so Kubernetes apps can connect to that external infrastructure.
- Helmfile then deploys the CAVE apps into the cluster using those values, referencing the cave-helm-charts repository.

Note: The Helm charts target Google Cloud (GKE) and Google Cloud services (e.g., Pub/Sub, GCS, Workload Identity). Other Kubernetes platforms may require adjustments; see the cave-helm-charts README for portability notes.

### CAVE Diver

The `local_kubernetes` module renders `cave-diver.defaults.yaml` and adds the
`cave/cave-diver` release to `helmfile.yaml.example`. Configure durable storage
in the long-lived `local_infrastructure` Terragrunt unit:

```hcl
inputs = {
  cave_diver_create_cache_bucket    = true
  cave_diver_create_userdata_bucket = true
  cave_diver_create_content_bucket  = true
}
```

The static module exposes the resolved names/URI as
`cave_diver_cache_bucket_name`, `cave_diver_gcs_prefix`,
`cave_diver_userdata_bucket_name`, `cave_diver_content_bucket_name`, and
`cave_diver_content_base_uri`; pass those
dependency outputs to the `local_kubernetes` unit as shown in the Cookiecutter
template. Passing the resolved prefix is important: it guarantees the app
writes into the same partitions targeted by the bucket lifecycle. Created
cache buckets include rules for `<prefix>/default/` (2 days) and
`<prefix>/longlived/` (730 days). Marker files and dataset content do not
match those rules.

Personal recipes go in the separate userdata bucket, never in the cache
bucket: they are the only copy of something a user made, and a cache is
disposable. The userdata bucket has no lifecycle rules, keeps the GCS default
soft-delete window, and has object versioning on. Layout is
`userdata/<user_id>/<datastack>/<id>.yaml`, so copying recipes between users
or projects is a plain object copy. Without it, personal recipes stay in each
user's browser.

Soft delete is off on a managed cache bucket
(`cave_diver_cache_soft_delete_retention_days = 0`). Everything in it can be
regenerated from CAVE, and GCS soft delete (7 days by default) would keep every
expired cache object billable for that long, multiplying what a two-day cache
costs to store. Set the input to `null` for the GCS default, or to 7-90 days.
The userdata bucket is the opposite case and keeps soft delete.

The generated `helmfile.yaml.example` lists the `cave-diver` release with
`installed: false`. The chart will not render until
`caveDiver.deploymentConfig.files` holds at least one datastack YAML, so enable
the release once `cave-diver.yaml.gotmpl` supplies it.

To use existing buckets instead, keep the corresponding create flag false and
provide its name:

```hcl
inputs = {
  cave_diver_create_cache_bucket   = false
  cave_diver_cache_bucket_name     = "existing-cache-bucket"
  cave_diver_create_content_bucket = false
  cave_diver_content_bucket_name   = "existing-content-bucket"
}
```

Terraform cannot safely auto-probe a globally named GCS bucket and then decide
whether to declare it—the failed lookup aborts planning, while declaring an
existing bucket requires import—so the create flags make ownership explicit.
Existing buckets retain their externally managed lifecycle configuration.

When any resolved `gs://` input is present, the Kubernetes module creates a
dedicated Google ServiceAccount and Kubernetes ServiceAccount, binds them with
GKE Workload Identity, and grants only `roles/storage.objectUser` on the cache
and userdata buckets plus `roles/storage.objectViewer` on separate content
buckets. It
creates no JSON service-account key and no CAVE token secret.

Deployment-owned YAML stays in the environment repository. Add a
`cave-diver.yaml.gotmpl` after the generated defaults in Helmfile and populate
`caveDiver.deploymentConfig.files` with Helmfile's `readFile`; the chart
projects those keys into `/app/config`. Recipes under the GCS content URI form
the independently updated dataset layer, while personal recipes use the
userdata bucket. See the cave-diver chart README for the complete
file example and path contract.

### Visual overview

![CAVE on GCP – Architecture](docs/architecture.png)

See docs/architecture.svg for a high-level diagram of how Terragrunt, Terraform modules, Helmfile, and Helm fit together, including which layers persist across clusters and which are per-cluster.

## Module types and environments

For each environment/cluster, there are two kinds of Terraform modules, which we recommend coordinating with Terragrunt to share inputs and apply in order:

1) "static" – resources that should persist across Kubernetes clusters (e.g., databases, Redis, networks, buckets). This lets you spin up a new cluster version while reusing the same backend services.
2) "cluster" – the Kubernetes cluster and in-cluster prerequisites (e.g., GKE cluster, node pools, base addons) plus templating of app configuration values produced from infrastructure outputs.

Because CAVE has both global and local clusters, there will eventually be four modules:
- local_infrastructure
- local_cluster
- global_infrastructure
- global_cluster

Terragrunt is used to coordinate these modules, provide shared inputs (project, region, prefixes), and manage ordering.

## Cookiecutter and migration from legacy templates

If you are migrating from CAVEdeployment-style legacy templates, we provide a cookiecutter template to scaffold a Terragrunt environment repo and helpers to import existing "infrastructure" resources into Terraform/Terragrunt state. See `cookiecutter_templates/local_cave/` and the QUICKSTART for details.

## Migration from CAVEdeployment 
If you already have a deployment that used CAVEdeployment
to get existing resources properly mapped into terraform that were created outside of it you need to import them 
from the environment folder.

We have made two scripts to assist with this process. To use them navigate to your infrastrucutre directories ({{deployment_description}}/{{static}}), and then run ../scripts/import

### todo
1. for global figure out oauth secret integration with terragrunt or add to manual step before going to helm 
2. consider adding scalers to global deployments
3. write instructions about when/how to do the cavetoken thing with global and/or local
4. recheck how the postgres username/password flow is suppose to work and is well documented.
5. fix the CSRF secrets in info (maybe others too)
6. figure out AUTH secret key
7. fix the run_cloudsql_proxy.sh to work for helmfile
8. make a global cookiecutter template
9. need to get cluster_name, cluster_prefix, domain_name, all straight, how many do we want/need.. v5, api5, api, em.brain.allen-tech.org, etc. 
  cluster_prefix: api5
  domain_names:
    - api.em.allen-tech.org (production URL)
    - api5.em.allen-tech.org (automatically made)
  cluster_name: {{ cluster_prefix }}-cave
