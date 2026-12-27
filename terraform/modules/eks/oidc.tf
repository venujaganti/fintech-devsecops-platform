data "tls_certificate" "cluster" {
  url = aws_eks_cluster.this.identity[0].oidc[0].issuer
}

output "oidc_issuer_url" {
  description = "OIDC issuer URL for IRSA provider configuration."
  value       = aws_eks_cluster.this.identity[0].oidc[0].issuer
}

output "oidc_issuer_hostpath" {
  description = "OIDC issuer host and path without the https:// prefix."
  value       = trimprefix(aws_eks_cluster.this.identity[0].oidc[0].issuer, "https://")
}
