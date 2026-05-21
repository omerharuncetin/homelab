variable "gitea_admin_username" {
  description = "The administrator username for Gitea."
  type        = string
  default     = "omer"
}

variable "gitea_admin_password" {
  description = "The administrator password for Gitea."
  type        = string
  sensitive   = true
}

variable "gitea_admin_email" {
  description = "The administrator email for Gitea."
  type        = string
  default     = "omer@omer-lab.com"
}

variable "postgre_password" {
  description = "The password for the PostgreSQL superuser / application database user."
  type        = string
  sensitive   = true
}

variable "kube_config_path" {
  description = "The local file path to the kubeconfig file used for Kubernetes/Helm authentication."
  type        = string
  default     = "~/.kube/config"
}

variable "homelab_domain" {
  description = "The base root domain name used for external ingress routing across services."
  type        = string
  default     = "omer-lab.com"
}

variable "gitea_chart_version" {
  description = "The Helm chart version to deploy for Gitea."
  type        = string
  default     = "10.6.0"
}

variable "traefik_chart_version" {
  description = "The Helm chart version to deploy for Traefik Ingress."
  type        = string
  default     = "26.1.0"
}

variable "gitea_storage_class" {
  description = "The StorageClass name to allocate for Gitea persistence."
  type        = string
  default     = "local-ssd"
}

variable "gitea_storage_size" {
  description = "The size of the Gitea persistence volume claim."
  type        = string
  default     = "20Gi"
}

variable "postgresql_host" {
  description = "The internal Kubernetes DNS endpoint of the CloudNativePG PostgreSQL database cluster."
  type        = string
  default     = "homelab-postgres-rw.databases.svc.cluster.local:5432"
}
