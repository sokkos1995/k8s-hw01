resource "yandex_vpc_network" "k8s" {
  name = var.vpc_name
}

resource "yandex_vpc_subnet" "k8s" {
  name           = var.vpc_name
  zone           = var.default_zone
  network_id     = yandex_vpc_network.k8s.id
  v4_cidr_blocks = var.default_cidr
}

data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2404-lts-oslogin"
}

resource "yandex_compute_instance" "k8s" {
  name        = "microk8s"
  hostname    = "microk8s"
  platform_id = "standard-v1"
  zone        = var.default_zone

  resources {
    cores         = 2
    memory        = 4
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.image_id
      type     = "network-hdd"
      size     = 20
    }
  }

  metadata = local.metadata

  scheduling_policy {
    preemptible = true
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.k8s.id
    nat       = true
  }

  allow_stopping_for_update = true
}
