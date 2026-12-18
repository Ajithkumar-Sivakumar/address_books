terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
  }
}

provider "azurerm" {
  subscription_id = var.subscription_id
  features {}
}

resource "azurerm_resource_group" "kube" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    environment = "teaching"
    cluster     = var.cluster_name
  }
}

resource "azurerm_virtual_network" "kube" {
  name                = "${var.cluster_name}-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.kube.location
  resource_group_name = azurerm_resource_group.kube.name
}

resource "azurerm_subnet" "kube" {
  name                 = "${var.cluster_name}-subnet"
  resource_group_name  = azurerm_resource_group.kube.name
  virtual_network_name = azurerm_virtual_network.kube.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_network_security_group" "kube" {
  name                = "${var.cluster_name}-nsg"
  location            = azurerm_resource_group.kube.location
  resource_group_name = azurerm_resource_group.kube.name

  security_rule {
    name                       = "SSH"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.admin_source_cidr
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "KubernetesAPI"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "6443"
    source_address_prefix      = var.admin_source_cidr
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "KubernetesAPIInternal"
    priority                   = 109
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "7550"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "NodePorts"
    priority                   = 120
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "30000-32767"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "tls_private_key" "ssh" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "local_sensitive_file" "private_key" {
  count           = var.write_ssh_private_key_file ? 1 : 0
  filename        = "${path.module}/${var.ssh_private_key_file}"
  content         = tls_private_key.ssh.private_key_pem
  file_permission = "0600"
}

locals {
  nodes = {
    master = {
      name       = "kube-demo-master"
      private_ip = "10.0.1.4"
      role       = "master"
    }
    worker = {
      name       = "kube-demo-worker"
      private_ip = "10.0.1.5"
      role       = "worker"
    }
  }
}

resource "azurerm_public_ip" "nodes" {
  for_each            = local.nodes
  name                = "${each.value.name}-pip"
  location            = azurerm_resource_group.kube.location
  resource_group_name = azurerm_resource_group.kube.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "nodes" {
  for_each            = local.nodes
  name                = "${each.value.name}-nic"
  location            = azurerm_resource_group.kube.location
  resource_group_name = azurerm_resource_group.kube.name

  ip_configuration {
    name                          = "primary"
    subnet_id                     = azurerm_subnet.kube.id
    private_ip_address_allocation = "Static"
    private_ip_address            = each.value.private_ip
    public_ip_address_id          = azurerm_public_ip.nodes[each.key].id
  }
}

resource "azurerm_network_interface_security_group_association" "nodes" {
  for_each                  = local.nodes
  network_interface_id      = azurerm_network_interface.nodes[each.key].id
  network_security_group_id = azurerm_network_security_group.kube.id
}

resource "azurerm_linux_virtual_machine" "nodes" {
  for_each                        = local.nodes
  name                            = each.value.name
  location                        = azurerm_resource_group.kube.location
  resource_group_name             = azurerm_resource_group.kube.name
  size                            = var.vm_size
  admin_username                  = "azureuser"
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.nodes[each.key].id]

  admin_ssh_key {
    username   = "azureuser"
    public_key = tls_private_key.ssh.public_key_openssh
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  custom_data = base64encode(templatefile("${path.module}/cloud-init/${each.key}.yaml", {
    cluster_name = var.cluster_name
  }))

  tags = {
    cluster = var.cluster_name
    role    = each.value.role
  }
}
