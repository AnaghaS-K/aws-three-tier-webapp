variable "ec2_sg_id"                 { type = string }
variable "iam_instance_profile_name" { type = string }
variable "project_name"              { type = string }
variable "public_subnet_ids" { type = list(string) }
variable "target_group_arn"  { type = string }
