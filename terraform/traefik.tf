# ── Traefik Ingress Controller ──────────────────────────────────────────────────

resource "helm_release" "traefik" {
  name             = "traefik"
  repository       = "https://helm.traefik.io/traefik"
  chart            = "traefik"
  namespace        = "traefik"
  create_namespace = true
  version          = var.traefik_chart_version

  values = [
    yamlencode({
      service = {
        type = "NodePort"
      }
      ports = {
        web = {
          port     = 8000
          nodePort = 30080 # This fixes your Nginx 502
        }
        websecure = {
          port     = 8443
          nodePort = 30443
        }
      }
      # This allows Traefik to see the middleware.yaml files later
      providers = {
        kubernetesIngress = {
          enabled = true
        }
        kubernetesCRD = {
          enabled = true
          allowEmptyServices = true # Required for Sablier to work with scaled-to-zero pods
        }
      }
      # Enable Sablier plugin
      experimental = {
        plugins = {
          sablier = {
            moduleName = "github.com/sablierapp/sablier-traefik-plugin"
            version    = "v1.1.0"
          }
        }
      }
    })
  ]
}
