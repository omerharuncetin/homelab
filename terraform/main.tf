# ── Gitea Repository ──────────────────────────────────────────────────────────

resource "gitea_repository" "homelab" {
  depends_on  = [helm_release.gitea]
  name        = "homelab-gitops"
  description = "Homelab GitOps — Flux CD managed"
  username    = var.gitea_admin_username
  private     = true
  auto_init   = true
  default_branch = "main"
}

# ── Flux CD Bootstrap ──────────────────────────────────────────────────────────

resource "flux_bootstrap_git" "homelab" {
  depends_on         = [gitea_repository.homelab]
  embedded_manifests = true
  path               = "clusters/homelab"
  interval           = "1m"
}
