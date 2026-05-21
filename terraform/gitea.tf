# ── Gitea ──────────────────────────────────────────────────────────────────────
# Gitea is bootstrapped first via Helm before Flux, since Flux needs a Git remote.

resource "helm_release" "gitea" {
  name             = "gitea"
  namespace        = "gitea"
  create_namespace = true
  repository       = "https://dl.gitea.com/charts/"
  chart            = "gitea"
  version          = var.gitea_chart_version
  wait             = true
  timeout          = 300

  values = [
    yamlencode({
      ingress = {
        enabled   = true
        className = "traefik"
        hosts = [{
          host  = "git.${var.homelab_domain}"
          paths = [{ path = "/", pathType = "Prefix" }]
        }]
      }
      gitea = {
        admin = {
          username = var.gitea_admin_username
          password = var.gitea_admin_password
          email    = var.gitea_admin_email
        }
        config = {
          server = {
            DOMAIN    = "git.${var.homelab_domain}"
            ROOT_URL  = "https://git.${var.homelab_domain}"
            HTTP_PORT = 3002
          }

          database = {
            DB_TYPE  = "postgres"
            HOST     = var.postgresql_host
            NAME     = "app"
            USER     = "app"
            PASSWD   = var.postgre_password
            SSL_MODE = "disable"
          }

          actions = {
            ENABLED = true
          }
        }
      }
      # Ensure the old internal Postgres is turned off
      postgresql    = { enabled = false }
      postgresql-ha = { enabled = false }
      redis-cluster = { enabled = false }
      persistence = {
        enabled      = true
        storageClass = var.gitea_storage_class
        size         = var.gitea_storage_size
      }
    })
  ]
}
