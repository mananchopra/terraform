# Design Doc

## How it works

The setup creates N sandboxes in one GCP project. Each sandbox is basically its own little isolated environment with a VPC, VM, database, etc.

### What's in each sandbox

**Networking stuff:**
- VPC (custom mode, I disabled auto-subnets because we want control)
- One subnet with a /24 CIDR - gives us 254 usable IPs per sandbox
- Each sandbox gets 10.N.0.0/24 where N is just the index
- Enabled private Google access so VMs can hit GCP APIs without needing public IPs

**Compute:**
- e2-micro VM running Debian 11
- Has both private IP (10.N.0.2 typically) and public IP
- OS Login is on for SSH access

**Identity:**
- Each sandbox gets its own service account
- Gave it some basic roles: Compute Admin, Storage Viewer, BigQuery Data Editor
- The VM runs as this SA

**Data:**
- BigQuery dataset (in US multi-region)
- Cloud SQL PostgreSQL 14, smallest instance (db-f1-micro)
- Database only has private IP, connected via VPC peering

**Security:**
- Firewall rules to lock things down
- DB passwords stored in Secret Manager

### Scaling approach

Using Terraform's count parameter to just replicate everything N times. Pretty straightforward - if you want 3 sandboxes, it creates 3 of everything.

Growth is linear (O(N)) which is fine for this use case. Theoretically could do 256 sandboxes before running out of 10.0.0.0/8 space, but you'll hit quota limits way before that.

## Isolation

The main isolation is VPC-level. Each sandbox lives in its own VPC with no peering, no shared VPC, nothing. They literally can't talk to each other at the network layer.

### Firewall setup

Three rules per sandbox:

1. **Allow internal** (priority 1000) - lets everything inside the subnet talk to each other. Needed for VM to reach Cloud SQL.

2. **Allow IAP** (priority 1000) - allows SSH from Google's IAP service (35.235.240.0/20). This is how you get into the VMs without exposing SSH to the whole internet.

3. **Deny everything else** (priority 65534) - catch-all deny rule. Anything that didn't match the allows gets blocked.

Lower priority numbers go first, so the allows run before the deny.

### Identity isolation

Each sandbox has its own service account. The BigQuery datasets are set up to only allow access from their own sandbox's SA.

One limitation - IAM is project-scoped not VPC-scoped, so technically the service accounts CAN see each other. But the BigQuery ACLs prevent actual data access.

## How to access stuff

### Getting into VMs

I set it up to use IAP:
```bash
gcloud compute ssh sandbox-0-vm --zone=us-central1-a --tunnel-through-iap
```

Benefits of IAP:
- Don't need to expose SSH publicly
- Uses your Google account for auth
- Everything gets logged
- Encrypted tunnel

You could also just SSH directly to the external IP but that's less secure.

### Database access

From the VM:
```bash
psql "host=<private-ip> dbname=sandbox-0-app-db user=sandbox-user"
```

Password is in Secret Manager - didn't want to put it in terraform outputs.

### BigQuery

Just use workload identity or your normal gcloud credentials. Nothing special needed.

## Scaling limits

Right now the default VPC quota is 5 per project. So you can do 5 sandboxes out of the box.

You can request quota increases up to 100 or so. Beyond that you'd probably want to split into multiple projects.

Theoretical max is 256 sandboxes (due to IP addressing) but realistically:
- VPC quota maxes out
- CPU quota becomes an issue
- Managing 100+ sandboxes in one project gets messy

For 20+ sandboxes I'd probably go multi-project. For 100+ maybe project-per-sandbox or switch to GKE namespaces instead.
