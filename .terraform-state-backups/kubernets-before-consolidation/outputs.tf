output "resource_group_name" {
  value = azurerm_resource_group.kube.name
}

output "cluster_name" {
  value = var.cluster_name
}

output "public_ips" {
  value = {
    for name, ip in azurerm_public_ip.nodes :
    name => ip.ip_address
  }
}

output "private_ips" {
  value = {
    for name, nic in azurerm_network_interface.nodes :
    name => nic.private_ip_address
  }
}

output "master_public_ip" {
  value = azurerm_public_ip.nodes["master"].ip_address
}

output "worker_public_ip" {
  value = azurerm_public_ip.nodes["worker"].ip_address
}

output "ssh_private_key_file" {
  value       = var.write_ssh_private_key_file ? local_sensitive_file.private_key[0].filename : null
  description = "Path to the generated private key; keep this file secret."
  sensitive   = true
}
