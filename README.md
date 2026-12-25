# aws-three-tier-webapp
Highly available 3-tier web app on AWS, built via console and Terraform

## Architecture

![Architecture Diagram](screenshots/Architecture-Diagram.png)

### Step 0: Billing Alarm
Set up a CloudWatch billing alarm (us-east-1) to alert via SNS email if total account 
charges exceed $1, as a safety check while building in the free tier.
![Billing Alarm](screenshots/Step0-billing-alarm.png)

"Billing alarm was created manually via console; Terraform equivalent included in main.tf for reference — not applied, to avoid a duplicate alarm."

### Step 1: VPC, Subnets, Internet Gateway, Route Tables
Custom VPC (`10.0.0.0/16`) across 2 Availability Zones — 2 public subnets (routed to an Internet
Gateway) and 2 private subnets (local routing only, for the database layer).

![VPC and Subnets](screenshots/Step1-Create-VPC-and-Subnets.png)

**Terraform equivalent:** [`terraform/modules/network/`](terraform/modules/network/)


### Step 2: Security Groups
Created three security groups forming a tier-scoped chain — each layer only accepts traffic from
the layer in front of it, not from the internet directly:
- **alb-sg**: allows HTTP (80) from the internet
- **ec2-sg**: allows HTTP (80) from alb-sg only
- **rds-sg**: allows MySQL (3306) from ec2-sg only

![Security Groups](screenshots/Step2-Create-security-groups-for-ALB-EC2-RDS.png)

**Terraform equivalent:** [`terraform/modules/security/`](terraform/modules/security/)


### Step 3: IAM Role for EC2
Created an IAM role for EC2 instances with the AmazonSSMManagedInstanceCore policy attached,
allowing instance access via AWS Systems Manager Session Manager instead of SSH key pairs —
removing the need for open inbound SSH ports.

![IAM Role](screenshots/Step3-Create-IAM-role-for-EC2.png)

**Terraform equivalent:** [`terraform/modules/security/`](terraform/modules/security/)


### Step 4: Launch Template
Created a launch template (Amazon Linux 2023, t3.micro) that attaches the EC2 security group and
IAM instance profile, with a user data script that installs nginx and shows the instance ID on
the page, so load balancing is visible later.

![Launch Template](screenshots/Step4-Launch-Template.png)

**Terraform equivalent:** [`terraform/modules/compute/`](terraform/modules/compute/)


### Step 5: Target Group and Application Load Balancer
Created a target group with HTTP health checks on `/` and an internet-facing Application Load
Balancer across both public subnets, with an HTTP:80 listener forwarding to the target group.

![Load Balancer](screenshots/Step5-Create-ALB.png)

**Terraform equivalent:** [`terraform/modules/alb/`](terraform/modules/alb/)


### Step 6: Auto Scaling Group
Created an Auto Scaling Group (min 2, desired 2, max 4) across both public subnets using the
launch template, attached to the load balancer's target group with ELB health checks, and a
target-tracking policy that scales on 60% average CPU.

![Auto Scaling Group](screenshots/Step6-Create-ASG.png)

**Terraform equivalent:** [`terraform/modules/compute/`](terraform/modules/compute/)


### Step 7: RDS Database
Created a MySQL RDS instance (db.t3.micro, 20 GiB) in a DB subnet group spanning the two private
subnets, with public access disabled and the rds-sg security group attached, so only the EC2
tier can reach it on port 3306.

![RDS Database](screenshots/Step7-Create-RDS.png)

**Terraform equivalent:** [`terraform/modules/database/`](terraform/modules/database/)


### Step 8: Testing and Cleanup
Verified the full path by opening the ALB DNS name in a browser and refreshing to confirm traffic
was served by different instances. Tested high availability by manually terminating an instance and
watching the Auto Scaling Group launch a replacement that became healthy in the target group.

![Target Group](screenshots/Step8-Target-Group-Healthy.png)
![ASG Activity](screenshots/Step8-ASG-Activity.png)
![RDS Available](screenshots/Step8-RDS-Available.png)
![ALB in Browser](screenshots/Step8-ALB-Browser.png)

**Troubleshooting note:** The page initially showed a blank instance ID. Amazon Linux 2023
enforces IMDSv2, so the user data script had to request a session token before reading the
instance metadata. Updated the script accordingly.

