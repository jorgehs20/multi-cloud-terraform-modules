# Provider Feature Matrix

Detailed comparison of features across AWS, GCP, and Azure as implemented in these modules.

## Compute Module

| Feature | AWS | GCP | Azure |
|---------|-----|-----|-------|
| Scaling mechanism | Auto Scaling Group | Managed Instance Group | VM Scale Set |
| Launch config | Launch Template | Instance Template | VMSS config |
| Auto-healing | ELB health checks | Auto-healing policy | Automatic instance repair |
| Scaling policy | Target tracking / Step | CPU utilization target | Metric-based rules |
| Update strategy | Rolling (configurable) | Proactive replace | Rolling upgrade |
| OS hardening | IMDSv2 required | Shielded VM + OS Login | Trusted launch |
| Min scale time | ~2-3 minutes | ~1-2 minutes | ~3-5 minutes |

## Networking Module

| Feature | AWS | GCP | Azure |
|---------|-----|-----|-------|
| Network type | VPC | VPC | VNet |
| Subnets | Per-AZ, CIDR-based | Regional, CIDR-based | Per-VNet, CIDR-based |
| Firewalling | Security Groups (stateful) | Firewall Rules (stateful) | NSGs (stateful) |
| Internet access | Internet Gateway | Cloud NAT + Router | Default outbound |
| Flow logs | VPC Flow Logs → CloudWatch | Subnet flow logs | NSG Flow Logs → Storage |
| DNS | Route 53 (private zones) | Cloud DNS (private zones) | Azure DNS (private zones) |
| Peering | VPC Peering | VPC Peering | VNet Peering |
| Transit | Transit Gateway | NCC / HA VPN | Virtual WAN |

## Kubernetes Module

| Feature | AWS (EKS) | GCP (GKE) | Azure (AKS) |
|---------|-----------|-----------|-------------|
| Control plane | AWS-managed | Google-managed | Azure-managed |
| Control plane SLA | 99.95% | 99.95% | 99.95% (paid) |
| Node autoscaling | Cluster Autoscaler | Node auto-provisioning | Cluster Autoscaler |
| Network plugin | VPC CNI | Calico / Dataplane V2 | Azure CNI / Calico |
| Secrets encryption | KMS envelope | Customer-managed keys | Azure Key Vault |
| Identity | IRSA / Pod Identity | Workload Identity | Workload Identity |
| Max nodes/cluster | 5,000 | 15,000 | 5,000 |
| Logging | CloudWatch | Cloud Logging | Azure Monitor |
| Service mesh | App Mesh / Istio | Anthos Service Mesh | Open Service Mesh |
| Release channels | — | Rapid/Regular/Stable | — |
| Spot/Preemptible | Spot instances | Spot VMs | Spot VMs |

## Instance Type Mapping

| Abstract Size | AWS | GCP | Azure |
|---------------|-----|-----|-------|
| `small` | t3.small (2 vCPU, 2GB) | e2-small (0.5-2 vCPU, 2GB) | Standard_B1ms (1 vCPU, 2GB) |
| `medium` | t3.medium (2 vCPU, 4GB) | e2-medium (1-2 vCPU, 4GB) | Standard_B2s (2 vCPU, 4GB) |
| `large` | m5.large (2 vCPU, 8GB) | e2-standard-2 (2 vCPU, 8GB) | Standard_D2s_v3 (2 vCPU, 8GB) |
| `xlarge` | m5.xlarge (4 vCPU, 16GB) | e2-standard-4 (4 vCPU, 16GB) | Standard_D4s_v3 (4 vCPU, 16GB) |

## Region Recommendations

| Use Case | AWS | GCP | Azure |
|----------|-----|-----|-------|
| Europe (GDPR) | eu-west-1 (Ireland) | europe-west1 (Belgium) | westeurope (Netherlands) |
| US East | us-east-1 (Virginia) | us-east1 (S. Carolina) | eastus (Virginia) |
| US West | us-west-2 (Oregon) | us-west1 (Oregon) | westus2 (Washington) |
| Asia Pacific | ap-southeast-1 (Singapore) | asia-southeast1 (Singapore) | southeastasia (Singapore) |

## Cost Comparison (approximate, on-demand)

| Instance Size | AWS ($/hr) | GCP ($/hr) | Azure ($/hr) |
|---------------|-----------|-----------|-------------|
| `small` | $0.0208 | $0.0168 | $0.0207 |
| `medium` | $0.0416 | $0.0335 | $0.0416 |
| `large` | $0.0960 | $0.0671 | $0.0960 |
| `xlarge` | $0.1920 | $0.1342 | $0.1920 |

*Prices vary by region. GCP sustained-use discounts apply automatically.*
