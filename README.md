# Week 4 Day 2 Challenge 1: AWS VPC Components (Dojo Jump)

Build a custom VPC by hand with a public and a private subnet, an internet gateway and route tables. Host the
[Dojo Jump](https://github.com/codeplatoon-devops/dojo-jump) game on Apache in the public subnet, run a second Apache
server in the private subnet, and explain why one is reachable from the internet and the other isn't.
The brief is in [`challenge-1-aws-vpc.md`](challenge-1-aws-vpc.md).

## Part 1: Delete and recreate the default VPC (not done, on purpose)

The brief allows skipping this step, and I did. This is a **shared class account**: the us-west-2 default VPC is used by
classmates' running resources, so deleting it would break their work. What the step teaches:
- A default VPC (`172.31.0.0/16`) comes with one public `/20` subnet per AZ, an internet gateway, a main route table
  with `0.0.0.0/0 → IGW`, and auto-assign public IP turned on. Everything is public by default.
- If it's deleted, **VPC → Your VPCs → Actions → Create default VPC** rebuilds the same layout.
- A custom VPC (below) starts empty: you choose the CIDR and subnets, decide what's public, and add every route yourself.

## Part 2: Custom VPC (us-west-2)

```text
chardon-w4-vpc  10.50.0.0/16   (vpc-09e61a31b6d26532b)
├── chardon-w4-public-a   10.50.1.0/24   us-west-2a  auto public IP ✔  → chardon-w4-public-rt
│     ├── chardon-w4-dojo-public  (t3.micro, Apache + Dojo Jump)  public IP 35.88.182.150
│     └── chardon-w4-nat  (NAT gateway, used by the private subnet for outbound only)
├── chardon-w4-private-a  10.50.11.0/24  us-west-2a  no public IP      → chardon-w4-private-rt
│     └── chardon-w4-apache-private  (t3.micro, Apache)  10.50.11.21 only
├── chardon-w4-public-b   10.50.2.0/24   us-west-2b  (spare, for later ALB/ASG work)
└── chardon-w4-private-b  10.50.12.0/24  us-west-2b  (spare)

chardon-w4-igw  (igw-0b91c00c1d55a85d1) attached to the VPC
chardon-w4-public-rt :  10.50.0.0/16 → local,  0.0.0.0/0 → igw-0b91c00c1d55a85d1
chardon-w4-private-rt:  10.50.0.0/16 → local,  0.0.0.0/0 → nat-0d6229f89cc6b63cc
```

Only one VPC slot was left in the class account (us-east-1, us-east-2 and us-west-1 are at their limit), so this VPC is
reused by my other Week 4 challenges. The extra `-b` subnets are for them.

| Step from the brief | How | Evidence |
|---|---|---|
| 1. VPC with a public and a private subnet | `create-vpc`, `create-subnet` ×4, `--map-public-ip-on-launch` on public subnets | [`evidence/vpc_cli_log.txt`](evidence/vpc_cli_log.txt), [`evidence/network-layout.txt`](evidence/network-layout.txt) |
| 2. Router, route tables, internet gateway | IGW + public route table (`0.0.0.0/0 → IGW`), private route table (local + NAT) | same |
| 3–4. EC2 in the public subnet with Apache + Dojo Jump, correct SG | [`user-data/public-dojo-jump.sh`](user-data/public-dojo-jump.sh); SG `chardon-w4-dojo-web-sg`: 80 from 0.0.0.0/0, 22 from my network | [`evidence/access-tests.txt`](evidence/access-tests.txt) |
| 5. EC2 in the private subnet with Apache, not publicly reachable | [`user-data/private-apache.sh`](user-data/private-apache.sh); SG `chardon-w4-private-web-sg`: 80/22 from 10.50.0.0/16 only | same |

### Test results ([`evidence/access-tests.txt`](evidence/access-tests.txt))

```text
# Scenario 4: from my Mac, over the internet
$ curl http://35.88.182.150/            → HTTP 200, <title>Docker Dojo Jump</title>
$ curl http://35.88.182.150/main.js     → HTTP 200

# Scenario 5: from my Mac
Private server public IP: None
$ curl -m 8 http://10.50.11.21/         → timeout (exit 28): no route from the internet

# Scenario 5: from inside the VPC (SSH to the public server, then curl the private IP)
<h1>Private Apache server</h1><p>Private IP: 10.50.11.21 - reachable only from inside chardon-w4-vpc</p>
```

## Part 3: Why scenario 4 works and scenario 5 doesn't

For an instance to be reachable from the internet, **every** layer must allow it:

| Requirement | Public Dojo Jump server | Private Apache server |
|---|---|---|
| Public IPv4 address | ✅ 35.88.182.150 (subnet auto-assigns one) | ❌ none (private subnet doesn't auto-assign) |
| Subnet route to an internet gateway | ✅ `0.0.0.0/0 → igw` | ❌ `0.0.0.0/0 → NAT` (outbound-only) |
| Security group allows port 80 from the internet | ✅ `0.0.0.0/0` | ❌ only `10.50.0.0/16` |
| Network ACL | ✅ default (allow all) | ✅ default (allow all) |

- **Scenario 4 (reachable):** the IGW translates between the public IP and the instance's private IP, and the route table
  sends replies back out through it. The SG allows HTTP from anywhere, so the browser loads the game.
- **Scenario 5 (not reachable):** with no public IP, nothing on the internet can address the server. `10.50.11.21` is a private
  (RFC 1918) address that the internet doesn't route. The private route table points at a **NAT gateway**, which only allows
  connections the instance *starts*. That's how `dnf install httpd` worked, while new inbound connections are dropped.
  Even with a public IP, the SG only allows traffic from inside the VPC.
- **Yet it still works internally:** from the public server, `curl http://10.50.11.21` returns the page, because the `local` route
  connects every subnet in the VPC. This is the normal pattern: web tier public, app/database tier private.

## Cleanup

These resources are shared with my other Week 4 challenges. The full teardown (instances, NAT gateway, Elastic IP, IGW, subnets, VPC) is in the last
challenge's README. To remove only this challenge's servers:

```bash
aws ec2 terminate-instances --region us-west-2 --instance-ids i-0fdc709a22de466a4 i-0813018b938827636
```
