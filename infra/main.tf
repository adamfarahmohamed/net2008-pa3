terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

resource "docker_network" "pa3" {
  name = "pa3-net"
}

resource "docker_volume" "pa3" {
  name = "pa3-out"
}

resource "docker_image" "report" {
  name         = "debian:bookworm-slim"
  keep_locally = true
}

resource "docker_container" "app" {
  name     = "pa3-app"
  image    = "net2008-pa3:1.0"
  command  = ["/data/access.log", "/out"]
  must_run = true

  labels {
    label = "owner"
    value = var.student_id_last4
  }

  networks_advanced {
    name = docker_network.pa3.name
  }

  mounts {
    target    = "/data"
    source    = abspath("${path.module}/../data")
    type      = "bind"
    read_only = true
  }

  mounts {
    target = "/out"
    source = docker_volume.pa3.name
    type   = "volume"
  }
}

resource "docker_container" "report" {
  name  = "pa3-report"
  image = docker_image.report.image_id

  command = ["sleep", "infinity"]

  labels {
    label = "owner"
    value = var.student_id_last4
  }

  networks_advanced {
    name = docker_network.pa3.name
  }

  ports {
    internal = 80
    external = var.report_port
  }

  mounts {
    target = "/out"
    source = docker_volume.pa3.name
    type   = "volume"
  }
}
