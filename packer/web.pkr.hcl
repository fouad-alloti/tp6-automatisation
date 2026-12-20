packer {
  required_plugins {
    docker = {
      version = ">= 1.0.8"
      source  = "github.com/hashicorp/docker"
    }
  }
}

variable "image_version" {
  type    = string
  default = "1.0"
}

source "docker" "debian" {
  image  = "debian:12"
  commit = true
  changes = [
    "EXPOSE 80",
    "CMD [\"nginx\", \"-g\", \"daemon off;\"]"
  ]
}

build {
  name    = "tp-web"
  sources = ["source.docker.debian"]

  provisioner "shell" {
    environment_vars = ["DEBIAN_FRONTEND=noninteractive"]
    inline = [
      "apt-get update",
      "apt-get install -y --no-install-recommends nginx",
      "id -u webuser >/dev/null 2>&1 || useradd -r -m -s /usr/sbin/nologin webuser",
      "rm -f /var/www/html/index.nginx-debian.html",
      "apt-get clean",
      "rm -rf /var/lib/apt/lists/*"
    ]
  }

  provisioner "file" {
    source      = "files/index.html"
    destination = "/var/www/html/index.html"
  }

  post-processor "docker-tag" {
    repository = "tp/web"
    tags       = [var.image_version]
  }
}
