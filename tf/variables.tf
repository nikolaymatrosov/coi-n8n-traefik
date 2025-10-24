variable "cloud_id" {
  type = string
}

variable "folder_id" {
  type = string
}

variable "zone" {
  type    = string
  default = "ru-central1-a"
}

variable "certificate_id" {
  default = ""
}

locals {
  variables = {
    YC_GROUP_ID      = yandex_logging_group.coi.id,
    TRAEFIK_IMAGE    = local.traefik_image,
    SIDECAR_IMAGE    = local.sidecar_image,
    N8N_IMAGE        = local.n8n_image,
    SUBDOMAIN        = "n8n",
    DOMAIN_NAME      = "nikolaymatrosov.ru",
    GENERIC_TIMEZONE = "Europe/Belgrade",
    CERTIFICATE_ID   = var.certificate_id,
  }
}
