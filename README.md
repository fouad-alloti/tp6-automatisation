# TP6 - Chaîne d'automatisation d'infrastructure

M2 RSA - Module Virtualisation - Réalisé par Fouad ALLOTI

| Dossier | Outil | Rôle |
|---|---|---|
| `packer/` | Packer | Image Docker `tp/web:1.0` (Debian 12 + Nginx) |
| `vagrant/` | Vagrant | Environnement de développement : VM `web` + VM `db` |
| `terraform/` | Terraform | Déploiement déclaratif (provider Docker) |

La CI (`.github/workflows/ci.yml`) vérifie Packer et Terraform à chaque push.
Les secrets sont fournis par variables d'environnement (`DB_PASSWORD`, `TF_VAR_db_password`) et ne sont jamais versionnés.
