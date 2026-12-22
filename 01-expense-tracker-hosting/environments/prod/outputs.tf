output "alb_url" {
  value = "http://${module.compute.alb_dns_name}"
}

output "vpc_id" {
  value = module.network.vpc_id
}