output "service_name" {
  value       = kubernetes_service.httpbin.metadata[0].name
}

output "service_cluster_ip" {
  value       = kubernetes_service.httpbin.spec[0].cluster_ip
}

output "ingress_address" {
  value       = kubernetes_ingress_v1.httpbin.status[0].load_balancer[0].ingress[0].hostname
}
