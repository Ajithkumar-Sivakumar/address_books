variable "subscription_id" {
  description = "Azure subscription ID."
  type        = string
  default     = "c9a49954-d375-4b0c-a9ca-a0079d3edd4c"
}

variable "location" {
  description = "Azure region."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Resource group name."
  type        = string
  default     = "kube-rg"
}

variable "cluster_name" {
  description = "Kubernetes cluster name."
  type        = string
  default     = "kube-demo"
}

variable "vm_size" {
  description = "Azure VM size for the master and worker."
  type        = string
  default     = "Standard_B2s"
}

variable "admin_source_cidr" {
  description = "Public CIDR allowed to access SSH and the Kubernetes API."
  type        = string
}

variable "write_ssh_private_key_file" {
  description = "Write the generated SSH private key to a local file."
  type        = bool
  default     = true
}

variable "ssh_private_key_file" {
  description = "Local SSH private key filename."
  type        = string
  default     = "kube-demo.pem"
}
