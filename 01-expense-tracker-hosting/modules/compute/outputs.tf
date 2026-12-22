output "alb_dns_name" {
  value = aws_lb.web.dns_name
}

output "alb_arn" {
  value = aws_lb.web.arn
}

output "alb_security_group_id" {
  value = aws_security_group.alb.id
}

output "app_security_group_id" {
  value = aws_security_group.app.id
}

output "app_role_name" {
  value = aws_iam_role.app.name
}

output "asg_name" {
  value = aws_autoscaling_group.app.name
}