- IAM Identity Center gives short-lived credentials and central MFA. It's not advisable and not the best practises to use Long-lived keys, because they leak into repos and local machines
- Terraform state file is like a memory to the terraform. store this file in s3 with versioning, encryption and locking enabled so that it's not lost and no two engineers can corrupt the file.
- I'm using native s3 locking which replaces the s3+DynamoDB state locking and make sure state bucket is created priorly so that terraform can use it.
- "-backend-config" keeps environment-specific values out of committed code.
- IGW vs NAT:
An IGW gives two-way internet access to public subnets.
A NAT gateway gives private subnets outbound-only access.

