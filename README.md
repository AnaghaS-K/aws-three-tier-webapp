# aws-three-tier-webapp
Highly available 3-tier web app on AWS, built via console and Terraform

### Step 0: Billing Alarm
Set up a CloudWatch billing alarm (us-east-1) to alert via SNS email if total account 
charges exceed $1, as a safety check while building in the free tier.
![Billing Alarm](screenshots/step0-billing-alarm.png)

"Billing alarm was created manually via console; Terraform equivalent included in main.tf for reference — not applied, to avoid a duplicate alarm."
