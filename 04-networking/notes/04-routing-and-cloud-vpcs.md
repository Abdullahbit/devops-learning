# 04 - Routing Protocols & Cloud-Native VPC Networking

## Key Concepts

### How IP Routing Works
Routers forward packets across interconnected networks by matching a packet's **Destination IP** against entries in a **Routing Table** using **Longest Prefix Match** (a specific `/24` route always wins over a broader `/16` or `0.0.0.0/0` default route).

### Static vs. Dynamic Routing

| Approach | How Routes Are Maintained | Strengths | Trade-offs & Use Cases |
| :--- | :--- | :--- | :--- |
| **Static Routing** | Manually configured by engineers / IaC (e.g., AWS VPC Route Tables) | Predictable, zero routing protocol CPU/bandwidth overhead | Does not automatically reroute around link failures; best for simple, deterministic topologies |
| **Dynamic Routing** | Routers exchange topology updates automatically via routing protocols | Adapts automatically to link failures and scales across massive networks | Higher configuration complexity; powers enterprise cores, cloud Direct Connect/VPNs, and the public internet |

### Core Dynamic Routing Protocols
- **OSPF (Open Shortest Path First):** Interior Gateway Protocol (IGP) used *inside* a single organization's network. Uses **link-state** topology awareness (Dijkstra's shortest-path algorithm) to calculate fast internal routes.
- **BGP (Border Gateway Protocol):** Exterior Gateway Protocol (EGP) that glues the global internet together. Routes traffic *between* independent **Autonomous Systems (ASNs)** using a **path-vector** policy model (also used in AWS Transit Gateway / Site-to-Site VPN and Kubernetes CNI plugins like Calico/Cilium).

### Cloud-Native Networking (AWS VPC Fundamentals)
Cloud providers virtualize physical switches, routers, and firewalls into software-defined building blocks managed via API or Terraform:

1. **VPC (Virtual Private Cloud):** Your isolated virtual network in AWS defined by a primary private CIDR block (e.g., `10.0.0.0/16`).
2. **Subnets:** CIDR subdivisions of a VPC pinned to a single Availability Zone:
   - **Public Subnet:** Route table sends `0.0.0.0/0` traffic to an **Internet Gateway (IGW)**; instances with public IPs can receive direct internet traffic (e.g., Load Balancers, public NGINX bastion/web nodes).
   - **Private Subnet:** No direct route from the internet; outbound internet access (for OS patches or image pulls) flows one-way through a **NAT Gateway**.
3. **Gateways:**
   - **Internet Gateway (IGW):** Horizontally scaled VPC edge component enabling two-way internet connectivity for public subnets.
   - **NAT Gateway:** Managed PAT service living in a public subnet that lets private-subnet instances initiate outbound internet connections while blocking unsolicited inbound connections.
4. **Security Groups vs. NACLs:**
   - **Security Group (Instance/ENI level):** **Stateful** virtual firewall (if inbound TCP `80` is allowed, the outbound return traffic is allowed automatically). Implicit deny-all; supports allow rules only.
   - **Network ACL (Subnet level):** **Stateless** firewall requiring explicit inbound *and* outbound ephemeral port rules; supports both allow and deny rules.

## Commands

- `ip route show` - Inspect the Linux kernel routing table (default gateway and local subnet routes)
- `ip route get 1.1.1.1` - Show the exact outbound interface, gateway, and source IP Linux selects to reach a target IP
- `traceroute -n <host>` / `tracepath <host>` - Map Layer 3 router hops toward a destination without reverse-DNS delays

## Examples

```bash
# Inspect default gateway and local subnet routing on an AWS EC2 Ubuntu instance
ip route show
# Example output:
# default via 172.31.32.1 dev ens5 proto dhcp src 172.31.38.42 metric 100
# 172.31.32.0/20 dev ens5 proto kernel scope link src 172.31.38.42 metric 100

# Check which interface and source IP handles outbound traffic to Cloudflare DNS
ip route get 1.1.1.1
```

## Operational Takeaway

In AWS, "public subnet" isn't a checkbox—a subnet is only public if its **Route Table** has a `0.0.0.0/0` route pointing to an attached **Internet Gateway**, the instance has a public IPv4, and the **Security Group** explicitly permits the target port.
