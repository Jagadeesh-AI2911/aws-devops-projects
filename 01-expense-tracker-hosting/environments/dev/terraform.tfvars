environment        = "dev"
vpc_cidr           = "10.10.0.0/16"
az_count           = 2
single_nat_gateway = true
instance_type      = "t3.micro"
min_size           = 1
max_size           = 3
desired_capacity   = 2