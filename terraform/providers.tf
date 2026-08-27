terraform {
  required_providers {
    yandex = {
      source = "yandex-cloud/yandex"
    }
  }
  required_version = "~>1.15.0"
}

provider "yandex" {
  cloud_id                 = "b1g51e8snmd071om17j0"
  folder_id                = "b1gkfhvrdn8er82j6v3s"
  service_account_key_file = file("~/.authorized_key.json")
  zone                     = "ru-central1-a"
}
