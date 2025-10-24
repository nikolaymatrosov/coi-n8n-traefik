data "yandex_vpc_subnet" "subnet-a" {
    folder_id = var.folder_id
    name      = "default-ru-central1-a"
}