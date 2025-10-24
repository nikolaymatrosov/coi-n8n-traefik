data "yandex_compute_image" "coi" {
  family = "container-optimized-image"
}

resource "yandex_compute_disk" "data" {
  name      = "n8n-data-disk"
  folder_id = var.folder_id
  zone      = "ru-central1-a"
  type      = "network-hdd"
  size      = 20
}

resource "yandex_compute_instance" "coi-n8n" {
  name = "coi-n8n"

  zone               = "ru-central1-a"
  folder_id          = var.folder_id
  platform_id        = "standard-v3"
  service_account_id = yandex_iam_service_account.coi.id
  resources {
    memory = 2
    cores  = 2
  }
  boot_disk {
    mode = "READ_WRITE"
    initialize_params {
      image_id = data.yandex_compute_image.coi.id
      size     = 33
      type     = "network-ssd"
    }
  }
  secondary_disk {
    disk_id     = yandex_compute_disk.data.id
    device_name = "n8n-data"
    mode        = "READ_WRITE"

  }
  network_interface {
    subnet_id  = data.yandex_vpc_subnet.subnet-a.id
    nat        = true
  }

  metadata = {
    ssh-keys       = "ubuntu:${file("~/.ssh/id_rsa.pub")}"
    docker-compose = templatefile("./files/spec.yaml", local.variables)
    user-data      = data.cloudinit_config.user-data.rendered
  }

  depends_on = [
    yandex_iam_service_account.coi,
    yandex_logging_group.coi,
    null_resource.build,
    null_resource.traefik,
    null_resource.n8n,
  ]
}


data "yandex_dns_zone" "nikolaymatrosov" {
  name = "nikolaymatrosov-ru"
}

resource "yandex_dns_recordset" "n8n" {
  zone_id = data.yandex_dns_zone.nikolaymatrosov.id
  name    = "n8n.nikolaymatrosov.ru."
  type    = "A"
  ttl     = 600
  data    = [yandex_compute_instance.coi-n8n.network_interface.0.nat_ip_address]
  depends_on = [
    yandex_compute_instance.coi-n8n,
  ]
}
