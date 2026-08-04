# aws-three-tier-webapp
Highly available 3-tier web app on AWS, built via console and Terraform

### Step 0: Billing Alarm
Set up a CloudWatch billing alarm (us-east-1) to alert via SNS email if total account 
charges exceed $1, as a safety check while building in the free tier.
![Billing Alarm](screenshots/step0-billing-alarm.png)

"Billing alarm was created manually via console; Terraform equivalent included in main.tf for reference — not applied, to avoid a duplicate alarm."

### Step 1: VPC, Subnets, Internet Gateway, Route Tables
Custom VPC (`10.0.0.0/16`) across 2 Availability Zones — 2 public subnets (routed to an Internet
Gateway) and 2 private subnets (local routing only, for the database layer).

![VPC and Subnets](screenshots/step1-vpc.png)

**Terraform equivalent:** [`terraform/modules/network/`](terraform/modules/network/)
*(documented, not applied)*