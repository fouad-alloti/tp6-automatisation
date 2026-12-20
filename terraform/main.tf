terraform {
  required_version = ">= 1.5"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

# Réseau commun aux conteneurs
resource "docker_network" "tp" {
  name = "tp_net"
}

# N conteneurs web à partir de l'image construite avec Packer
resource "docker_container" "web" {
  count = var.nb_instances
  name  = "web-${count.index}"
  image = var.web_image

  ports {
    internal = 80
    external = var.base_port + count.index
  }

  networks_advanced {
    name = docker_network.tp.name
  }
}

# Image MariaDB
resource "docker_image" "mariadb" {
  name         = "mariadb:11"
  keep_locally = true
}

# Conteneur base de données sur le même réseau
resource "docker_container" "db" {
  name  = "db"
  image = docker_image.mariadb.image_id

  env = [
    "MARIADB_ROOT_PASSWORD=${var.db_password}",
    "MARIADB_DATABASE=tpdb",
  ]

  networks_advanced {
    name = docker_network.tp.name
  }
}
