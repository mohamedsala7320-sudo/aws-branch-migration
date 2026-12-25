# NileTech Architecture

```mermaid
flowchart LR
  B["Cairo branch (simulated)<br/>192.168.1.0/24<br/>strongSwan"]
  B -- Site-to-Site VPN --> VGW
  subgraph AWS["AWS eu-north-1"]
    subgraph VPC["VPC 10.10.0.0/16"]
      VGW["Virtual Private Gateway"]
      ALB["Internal ALB (2 AZs)"]
      subgraph A["AZ a"]
        PA["public 10.10.0.0/24<br/>NAT"]
        AA["app 10.10.10.0/24<br/>EC2"]
        DA["data 10.10.20.0/24<br/>RDS primary"]
      end
      subgraph Bz["AZ b"]
        PB["public 10.10.1.0/24"]
        AB["app 10.10.11.0/24<br/>EC2"]
        DB["data 10.10.21.0/24<br/>RDS standby"]
      end
    end
    S3["S3 department shares"]
  end
  VGW --> ALB
  ALB --> AA
  ALB --> AB
  AA --> DA
  AB --> DA
  DA -. replication .-> DB
  AA -. outbound .-> PA
  AB -. outbound .-> PA
  AA -. gateway endpoint .-> S3
  AB -. gateway endpoint .-> S3
```

## Design Decisions
1. Internal ALB: the portal is never exposed to the internet.
2. Three subnet tiers: the database has no internet route.
3. One NAT Gateway to save cost. Production would use one per AZ.
4. Single account. Production would separate accounts with AWS Organizations.
5. One branch is simulated. The other three repeat the same VPN config with their own CIDR.
