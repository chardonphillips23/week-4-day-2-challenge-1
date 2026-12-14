# Screenshot guide: Week 4 Day 2 Challenge 1 (custom VPC + Dojo Jump)

**How:** press `Cmd + Shift + 4`, then `Spacebar`, and click the window. Save each file into [`screenshots/`](screenshots/) with the name below, then push:

```bash
cd ~/Desktop/week-4-day-2-challenge-1 && git add screenshots && git commit -m "Add screenshots" && git push
```

**AWS console region:** **US West (Oregon) / us-west-2**, top right.

| # | File name | Where to go | What must be visible |
|---|---|---|---|
| 1 | `01_vpc.png` | VPC → **Your VPCs** → `chardon-w4-vpc` | CIDR `10.50.0.0/16`, state Available |
| 2 | `02_resource_map.png` | Same VPC → **Resource map** tab | Subnets → route tables → IGW / NAT, as a diagram |
| 3 | `03_subnets.png` | VPC → **Subnets**, filter VPC = `chardon-w4-vpc` | 2 public + 2 private subnets with CIDRs and AZs |
| 4 | `04_public_route_table.png` | VPC → **Route tables** → `chardon-w4-public-rt` → **Routes** tab | `0.0.0.0/0 → igw-…` |
| 5 | `05_private_route_table.png` | `chardon-w4-private-rt` → **Routes** tab | `0.0.0.0/0 → nat-…` (no IGW) |
| 6 | `06_internet_gateway.png` | VPC → **Internet gateways** → `chardon-w4-igw` | State **Attached** to `chardon-w4-vpc` |
| 7 | `07_instances.png` | EC2 → **Instances**, search `chardon-w4` | `dojo-public` with a public IP; `apache-private` with **no** public IP |
| 8 | `08_web_sg.png` | EC2 → **Security Groups** → `chardon-w4-dojo-web-sg` → Inbound rules | HTTP 80 from 0.0.0.0/0 |
| 9 | `09_private_sg.png` | `chardon-w4-private-web-sg` → Inbound rules | 80 and 22 from `10.50.0.0/16` only |
| 10 | `10_dojo_jump_browser.png` | Open **http://35.88.182.150** in Chrome and play a few seconds | The game running, with the IP in the address bar |
| 11 | `11_private_not_reachable.png` | Terminal: `curl -m 8 http://10.50.11.21/` | Times out: not reachable from the internet |
| 12 | `12_private_from_inside.png` | Terminal: `ssh -F /dev/null -i ~/.ssh/chardon-w4-key.pem ec2-user@35.88.182.150 "curl -s http://10.50.11.21/"` | "Private Apache server" HTML, reachable from inside the VPC |

The `-F /dev/null` in #12 skips your `~/.ssh/config`. Its first line contains a bare `cd`, which makes SSH refuse to run.
Fix that file, or keep using `-F /dev/null`.
