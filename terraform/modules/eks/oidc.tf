data "tls_certificate" "cluster" {
  url = aws_eks_cluster.this.identity[0].oidc[0].issuer
}

resource "aws_iam_openid_connect_provider" "cluster" {
  url             = aws_eks_cluster.this.identity[0].oidc[0].issuer
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.cluster.certificates[0].sha1_fingerprint]

  tags = var.tags
}

output "oidc_issuer_url" {
  description = "OIDC issuer URL for IRSA provider configuration."
  value       = aws_eks_cluster.this.identity[0].oidc[0].issuer
}

output "oidc_provider_arn" {
  description = "IAM OIDC provider ARN associated with this EKS cluster."
  value       = aws_iam_openid_connect_provider.cluster.arn
}

output "oidc_provider_thumbprint" {
  description = "OIDC issuer TLS certificate SHA-1 thumbprint."
  value       = data.tls_certificate.cluster.certificates[0].sha1_fingerprint
}
