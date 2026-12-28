output "instance_id" { value = aws_instance.admin.id }
output "public_ip" { value = aws_instance.admin.public_ip }
output "private_ip" { value = aws_instance.admin.private_ip }
output "security_group_id" { value = aws_security_group.admin.id }
output "key_name" { value = aws_key_pair.admin.key_name }
output "private_key_path" {
  description = "Local path where Terraform writes the generated PEM file. The key is also present in Terraform state; protect the state backend."
  value       = local_sensitive_file.admin_private_key.filename
}
