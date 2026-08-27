output "ssh_connection" {
  description = "Команда для подключения по SSH"
  value       = "ssh -o StrictHostKeyChecking=no ubuntu@${yandex_compute_instance.k8s.network_interface[0].nat_ip_address}"
}

output "external_ip" {
  description = "Публичный IP виртуальной машины"
  value       = yandex_compute_instance.k8s.network_interface[0].nat_ip_address
}

output "internal_ip" {
  description = "Внутренний IP виртуальной машины"
  value       = yandex_compute_instance.k8s.network_interface[0].ip_address
}
