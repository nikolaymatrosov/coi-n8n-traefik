resource "yandex_logging_group" "coi" {
  name      = "n8n-logging-group"
  folder_id = var.folder_id
}