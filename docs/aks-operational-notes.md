# AKS Operational Notes

Practical operating defaults for AKS clusters on Azure. These notes focus on
decisions that are easy to forget when writing Terraform: node pool separation,
autoscaler behavior, egress, upgrades, traffic management, and storage.

## Node pools

- Keep at least one dedicated system node pool.
- Run application workloads on user node pools.
- Use the `CriticalAddonsOnly=true:NoSchedule` taint on system pools when you
  want to keep application pods off system nodes.
- Choose the initial/default node pool name carefully. Some AKS node pool
  settings are easier to replace by creating a new pool than by mutating the
  existing one.
- For production, size the system pool to achieve fault tolerance and HA.
  Microsoft recommends three nodes for production system pools.

Terraform examples usually express this with a system pool plus separate
`azurerm_kubernetes_cluster_node_pool` resources for app pools.

## Autoscaler

AKS uses Cluster Autoscaler for node scaling. Scale-up is driven by pending pods:
if pods cannot be scheduled because requested resources are unavailable, the
autoscaler can add nodes within the configured min/max range.

For latency-sensitive or disruption-sensitive workloads, tune scale-down more
conservatively than the defaults. Useful knobs include:

- `scan_interval`
- `scale_down_unneeded`
- `scale_down_delay_after_add`
- `scale_down_utilization_threshold`
- `max_graceful_termination_sec`
- `max_unready_nodes`
- `max_unready_percentage`

Conservative scale-down is not mainly a cost optimization. It is a reliability
choice: fewer rapid drain cycles means fewer surprise evictions, fewer transient
502s, and fewer health check failures during busy periods.

Before enabling aggressive node autoscaling, make sure important workloads have:

- realistic CPU and memory requests,
- PodDisruptionBudgets,
- topology spread or affinity rules where zone balance matters,
- separate pools for long-running services and bursty jobs when their scheduling
  behavior differs.

## Networking and egress

Prefer Azure CNI Overlay for most new AKS clusters unless you have a specific
reason to consume pod IPs directly from the VNet. With overlay networking, pod
addresses come from a separate pod CIDR instead of consuming addresses from the
node subnet.

For bring-your-own VNet clusters, prefer explicit egress. A user-assigned NAT
Gateway is a good default when workloads or partner services need a stable
allowlisted outbound IP.

Example shape:

```hcl
network_profile {
  network_plugin      = "azure"
  network_plugin_mode = "overlay"
  load_balancer_sku   = "standard"
  outbound_type       = "userAssignedNATGateway"
  service_cidr        = "10.1.0.0/16"
  dns_service_ip      = "10.1.0.10"
}
```

Notes:

- Pick `service_cidr`, `dns_service_ip`, VNet CIDRs, and pod CIDRs together.
  Changing them later can be disruptive or impossible.
- NAT Gateway changes can change outbound IPs and break IP allowlists.
- If using dual-stack networking, check current AKS limitations before assuming
  NAT Gateway and every network policy mode are available.

## Upgrades

Treat node upgrades as a normal source of workload disruption. AKS can replace
nodes during Kubernetes upgrades, node image upgrades, and platform maintenance.

For production pools, tune upgrades intentionally:

- Use planned maintenance windows during low-traffic periods.
- Use `max_surge` to create temporary capacity during upgrades.
- Use `node_soak_duration_in_minutes` to pause between node replacements.
- Configure PDBs so drains can proceed without taking down too many replicas.
- Confirm VM quota can handle surge capacity before enabling automatic upgrades.

Microsoft's current production guidance recommends combining maintenance
windows, max surge, PDBs, node drain timeout, and node soak time. A higher
`max_surge` can speed upgrades, but it also requires quota and can still disturb
workloads if PDBs and readiness behavior are weak.

## Traffic management

For new AKS traffic management, use Gateway API. Current Azure options include
the AKS application routing Gateway API implementation and Application Gateway
for Containers with the ALB Controller.

## Storage

AKS clusters with CSI drivers provide built-in StorageClasses for Azure Disk and
Azure Files. These are useful defaults for general workloads:

- `managed-csi`
- `managed-csi-premium`
- `azurefile-csi`
- `azurefile-csi-premium`

Use Azure Disk for single-node `ReadWriteOnce` volumes. Use Azure Files when
multiple pods or nodes need shared file access. For production stateful
workloads, review redundancy, zone behavior, reclaim policy, and performance
tier instead of relying blindly on the default StorageClass.

Resources created for AKS node pools and managed storage often live in the AKS
node resource group, commonly named with an `MC_` prefix. Treat direct manual
changes in that resource group as risky unless the AKS documentation explicitly
allows the operation.

## References

- [AKS system node pools](https://learn.microsoft.com/en-us/azure/aks/use-system-pools)
- [AKS cluster autoscaler overview](https://learn.microsoft.com/en-us/azure/aks/cluster-autoscaler-overview)
- [Azure CNI Overlay for AKS](https://learn.microsoft.com/en-us/azure/aks/azure-cni-overlay)
- [AKS outbound types and NAT Gateway](https://learn.microsoft.com/en-us/azure/aks/egress-outboundtype)
- [AKS upgrade options and recommendations](https://learn.microsoft.com/en-us/azure/aks/upgrade-options)
- [Application Gateway for Containers](https://learn.microsoft.com/en-us/azure/application-gateway/for-containers/)
- [AKS CSI storage drivers](https://learn.microsoft.com/en-us/azure/aks/csi-storage-drivers)
