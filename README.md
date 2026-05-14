# Multi-Cloud Terraform Modules

Cloud-agnostic infrastructure modules for AWS, GCP, and Azure.

## Design Philosophy

These modules provide a **unified interface** with **provider-specific implementations**. You write infrastructure code once using cloud-agnostic variables, and the modules route to the correct provider resources based on `var.cloud_provider`.

- **Single API, multiple backends** — switch clouds by changing one variable
- **No lowest-common-denominator** — each provider implementation uses native best practices
- **Composable** — modules work independently or together as a full stack
- **Production-ready defaults** — secure, scalable configurations out of the box

## Module Catalog

| Module | Description | Providers |
|--------|-------------|-----------|
| `modules/compute` | Auto-scaling compute instances | AWS (ASG), GCP (MIG), Azure (VMSS) |
| `modules/networking` | Virtual networks with subnets | AWS (VPC), GCP (VPC), Azure (VNet) |
| `modules/kubernetes` | Managed Kubernetes clusters | AWS (EKS), GCP (GKE), Azure (AKS) |

## Provider Comparison

| Feature | AWS | GCP | Azure |
|---------|-----|-----|-------|
| Compute scaling | Auto Scaling Group | Managed Instance Group | VM Scale Set |
| Network isolation | VPC + Security Groups | VPC + Firewall Rules | VNet + NSGs |
| Managed K8s | EKS | GKE | AKS |
| Load balancing | ALB/NLB | Cloud LB | Azure LB |
| DNS | Route 53 | Cloud DNS | Azure DNS |

## Quick Start

```hcl
module "network" {
  source         = "./modules/networking"
  cloud_provider = "aws"
  project_name   = "my-app"
  vpc_cidr       = "10.0.0.0/16"
  environment    = "production"
}

module "compute" {
  source         = "./modules/compute"
  cloud_provider = "aws"
  project_name   = "my-app"
  instance_type  = "medium"
  min_size       = 2
  max_size       = 10
  environment    = "production"
}

module "kubernetes" {
  source           = "./modules/kubernetes"
  cloud_provider   = "aws"
  project_name     = "my-app"
  cluster_version  = "1.28"
  node_count       = 3
  environment      = "production"
}
```

## Examples

- [`examples/aws-full-stack`](examples/aws-full-stack/) — Complete AWS deployment
- [`examples/multi-cloud-dr`](examples/multi-cloud-dr/) — Active-passive disaster recovery across AWS + GCP

## Documentation

- [Design Philosophy](docs/design-philosophy.md)
- [Provider Feature Matrix](docs/provider-matrix.md)

## License

Apache 2.0 — See [LICENSE](LICENSE)
