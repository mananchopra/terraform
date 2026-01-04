# Thinking Questions

## Question 1: Scaling to 100+ sandboxes

### The problem

Once you hit 100+ sandboxes in one project, you start running into issues:
- VPC quota (default 5, max ~100 with increase)
- Firewall management gets annoying (each sandbox has 3 rules = 300+ rules)
- IAM is a mess with hundreds of service accounts

### How I'd handle it

**For 10-50 sandboxes:**
Split into multiple projects - maybe 3-5 projects with 10-20 sandboxes each. Group by team or environment (prod/dev/staging).

Benefits:
- Quota limits are per-project so you get 5x the headroom
- Easier billing attribution
- If one project has issues, others aren't affected

Downside is you need multiple terraform states or workspaces.

**For 50-200 sandboxes:**
Use GCP folders to organize. Something like:
```
Organization
└── Sandboxes folder
    ├── Production folder
    │   ├── Project 1 (50 sandboxes)
    │   └── Project 2 (50 sandboxes)
    └── Dev folder
        └── Project 3 (50 sandboxes)
```

This lets you set IAM policies at the folder level and they inherit down. Makes management easier.

**For 200+:**
Probably go project-per-sandbox at this point. Yeah it's more overhead, but:
- Perfect isolation
- Each sandbox has full quota limits
- Easy chargeback/billing
- Can't accidentally affect other sandboxes

### Shared services

With multiple projects you need shared stuff - logging, monitoring, maybe artifact registry.

Could do:
1. **Hub-and-spoke VPC** - central services project with VPC peering to all sandboxes
2. **Private Service Connect** - better isolation than peering
3. **Shared VPC** - but this weakens isolation so not ideal for this use case

For logging I'd use org-level log sinks pointing to BigQuery or Cloud Storage. Filter on project name to catch all sandboxes.

### Quota stuff

Request increases before you need them. Monitor usage and set up auto-scaling if you're really going big - like automatically create a new project when you hit 80% of quota.

## Question 2: GKE alternative

### The idea

Instead of VPC-per-sandbox, use one GKE cluster with namespace-per-sandbox. Way more lightweight.

```
GKE Cluster
├── Namespace: sandbox-0 (workload + policies + quota)
├── Namespace: sandbox-1
└── etc
```

### How to isolate

**Network:** Use NetworkPolicies to block cross-namespace traffic. Default deny everything, then allow pod-to-pod within namespace.

**Resources:** Set ResourceQuotas per namespace so one sandbox can't starve the others. Limit CPU, memory, pod count, etc.

**Identity:** Workload Identity maps k8s service accounts to GCP service accounts. Each namespace gets its own GCP SA.

**BigQuery:** Same Workload Identity approach. Dataset IAM ensures each namespace SA can only access its own dataset.

**Cloud SQL:** Two options -
1. Cloud SQL Proxy as a sidecar container (connects via GCP APIs)
2. Private IP if you're using a VPC-native cluster

### Comparison

GKE approach:
- Much cheaper (~$5-10/sandbox vs $15-30)
- Way faster to spin up (seconds vs minutes)
- Higher density (could do 100s on a few nodes)

But:
- Weaker isolation (namespace boundaries aren't as strong as VPCs)
- Shared kernel = potential security issues
- Needs k8s knowledge to manage

I'd use VMs for untrusted workloads or when you need strong isolation. GKE for cost-sensitive scenarios or when you need lots of sandboxes quickly.
