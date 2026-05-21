output "gitea_url" {
  description = "The external URL endpoint for the self-hosted Gitea instance."
  value       = "https://git.${var.homelab_domain}"
}

output "gitea_repository_ssh_url" {
  description = "The Git SSH clone URL for the bootstrapped homelab-gitops repository."
  value       = gitea_repository.homelab.ssh_url
}

output "gitea_repository_clone_url" {
  description = "The Git HTTP clone URL for the bootstrapped homelab-gitops repository."
  value       = gitea_repository.homelab.clone_url
}

output "flux_namespace" {
  description = "The namespace where Flux CD was bootstrapped and is currently running."
  value       = flux_bootstrap_git.homelab.namespace
}
