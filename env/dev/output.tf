output "alb_dns_name" {
  value = module.web.alb_dns_name
}
output "app_url" {
  value = "http://${module.web.alb_dns_name}"
}