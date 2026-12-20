output "web_containers" {
  description = "Noms des conteneurs web"
  value       = docker_container.web[*].name
}

output "web_urls" {
  description = "URLs d'accès aux conteneurs web"
  value       = [for c in docker_container.web : "http://localhost:${c.ports[0].external}"]
}

output "db_container" {
  description = "Nom du conteneur base de données"
  value       = docker_container.db.name
}
