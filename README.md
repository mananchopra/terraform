# GCP Sandbox Provisioning

Terraform setup for spinning up isolated sandbox environments on GCP. Pretty straightforward - each sandbox gets its own VPC, VM, database, and the works.

## What's Inside

Each sandbox includes:
- VPC with a private subnet
- Compute Engine VM (went with e2-micro to keep costs down)
- BigQuery Dataset
- Service Account with the right permissions
- Cloud SQL PostgreSQL with private IP
- Firewall rules to keep everything locked down

## Prerequisites

You'll need:
- Terraform >= 1.0
- gcloud CLI installed
- A GCP project with billing enabled (obviously)

### Enable the APIs

Run these before starting:
```bash
gcloud services enable compute.googleapis.com
gcloud services enable servicenetworking.googleapis.com
gcloud services enable sqladmin.googleapis.com
gcloud services enable bigquery.googleapis.com
gcloud services enable secretmanager.googleapis.com
```

## Setup

### 1. Get authenticated

```bash
gcloud auth login
gcloud auth application-default login
gcloud config set project YOUR-PROJECT-ID
gcloud auth application-default set-quota-project YOUR-PROJECT-ID
```

Note: If you're switching between work/personal accounts, you might need to run that last command to avoid quota issues.

### 2. Configure your variables

Copy the example file:
```bash
cp terraform.tfvars.example terraform.tfvars
```

Then edit terraform.tfvars:
```hcl
gcp_project_id = "your-actual-project-id"
gcp_region     = "us-central1"
sandbox_count  = 3
```

### 3. Initialize and deploy

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

The apply will take about 10-15 minutes because Cloud SQL is slow to provision. Grab a coffee.

## Using the sandboxes

### Check what got created

```bash
terraform output
```

You'll see something like:
```
sandboxes = {
  "0" = {
    name = "sandbox-0"
    vm_internal_ip = "10.0.0.2"
    vm_external_ip = "34.x.x.x"
    ...
  }
}
```

### SSH into a VM

I'd recommend using IAP:
```bash
gcloud compute ssh sandbox-0-vm --zone=us-central1-a --tunnel-through-iap
```

You can also just use the external IP if you prefer, but IAP is more secure.

### Connect to the database

From inside the VM:
```bash
psql "host=10.x.x.x dbname=sandbox-0-app-db user=sandbox-user"
```

The password is in Secret Manager:
```bash
gcloud secrets versions access latest --secret="sandbox-0-db-password"
```

### Query BigQuery

```bash
bq ls sandbox_0_dataset
```

### Scaling up/down

Just change the count and reapply:
```bash
terraform apply -var="sandbox_count=5"
```

## Architecture notes

Pretty simple setup - each sandbox is completely isolated in its own VPC. No cross-talk between sandboxes by design.

The subnet ranges are 10.N.0.0/24 where N is the sandbox number. Should support up to 256 sandboxes before running out of space, but you'll hit the VPC quota (default 5) way before that.

Firewall rules:
- Allow internal traffic within the subnet
- Allow SSH via IAP (35.235.240.0/20)
- Deny everything else

## Cost estimate

Roughly per sandbox:
- VPC: Free
- VM (e2-micro): ~$7/month
- Cloud SQL (db-f1-micro): ~$10/month
- BigQuery: Depends on usage

So about $15-20/month per sandbox if you keep them running 24/7.

## Cleanup

When you're done:
```bash
terraform destroy
```

Sometimes the Cloud SQL stuff gets stuck during destroy - if that happens, you might need to manually remove the service networking connections from state. The error message will tell you what to do.

## Troubleshooting

**Quota errors?**
Request an increase or reduce sandbox_count. Default VPC quota is only 5.

**API not enabled?**
Run the gcloud services enable commands from the prerequisites section.

**Authentication issues?**
Make sure you ran both `gcloud auth login` AND `gcloud auth application-default login`. They're different.

**Cloud SQL taking forever?**
Yeah, it's slow. 10-15 minutes is normal for the first instance in a new VPC.

## Project structure

```
terraform/
├── main.tf
├── variables.tf
├── outputs.tf
├── providers.tf
├── backend.tf
└── modules/sandbox/
    ├── vpc.tf
    ├── firewall.tf
    ├── compute.tf
    ├── iam.tf
    ├── bigquery.tf
    ├── database.tf
    └── outputs.tf
```

Nothing fancy, just modular Terraform that scales with count.

## Assumptions I made

- Using us-central1 region (change in tfvars if needed)
- Minimal Cloud SQL config (no backups, smallest tier)
- VMs get external IPs for internet access
- Debian 11 for the OS
- OS Login enabled for authentication
- Passwords go in Secret Manager instead of outputs

If any of these don't work for your use case, the code should be easy enough to modify.
