resource "terraform_data" "ansible_inventory" {
  depends_on = [yandex_compute_instance.k8s]

  provisioner "local-exec" {
    command = <<-EOT
      cat > "${abspath(path.module)}/inventory.ini" <<'EOF'
${templatefile("${path.module}/inventory.tftpl", {
  nat_ip = yandex_compute_instance.k8s.network_interface[0].nat_ip_address
})}
EOF
    EOT
    interpreter = ["/bin/bash", "-c"]
  }

  triggers_replace = {
    instance_id = yandex_compute_instance.k8s.id
    nat_ip      = yandex_compute_instance.k8s.network_interface[0].nat_ip_address
  }
}
