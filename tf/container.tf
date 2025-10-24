resource "yandex_container_registry" "n8n" {
  folder_id = var.folder_id
  name = "n8n"
}

data "external" "git_hash" {
  program = [
    "git",
    "log",
    "--pretty={\"sha\":\"%H\"}",
    "-1",
    "HEAD"
  ]
}

locals {
  sidecar_image = "cr.yandex/${yandex_container_registry.n8n.id}/yc-traefik-http-provider:${data.external.git_hash.result.sha}"
  traefik_image = "cr.yandex/${yandex_container_registry.n8n.id}/traefik:v3.3"
  n8n_image = "cr.yandex/${yandex_container_registry.n8n.id}/n8n:latest"
}

resource "null_resource" "build" {
  triggers = {
    git_sha = data.external.git_hash.result.sha
  }

  provisioner "local-exec" {
    command = "cd .. && docker build --platform linux/amd64 -t ${local.sidecar_image} . && docker push ${local.sidecar_image}"
  }
}

resource "null_resource" "traefik" {
    provisioner "local-exec" {
        command = "docker pull --platform linux/amd64 traefik:v3.3 && docker tag traefik:v3.3 ${local.traefik_image} && docker push ${local.traefik_image}"
    }
}

resource "null_resource" "n8n" {
    provisioner "local-exec" {
        command = "docker pull --platform linux/amd64 docker.n8n.io/n8nio/n8n && docker tag docker.n8n.io/n8nio/n8n ${local.n8n_image} && docker push ${local.n8n_image}"
    }
}