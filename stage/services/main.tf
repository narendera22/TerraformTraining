terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0.2"
    }
  }
  required_version = ">= 1.1.0"
}

# Configure the Microsoft Azure Provider
provider "azurerm" {
  features {

  }
  subscription_id = "51636fbf-de41-4177-9353-62ef12f8bb58"
}

######################      Reading a secret from HasiCorp Vault      ######################
/*
provider "vault" {
  address = "http://127.0.0.1:8200"
  token   = var.vault_token
}

data "vault_kv_secret_v2" "database" {
  mount = "secret"
  name  = "myappDatabase"
}

output "dbusername" {
  value     = data.vault_kv_secret_v2.database.data["username"]
  sensitive = true
}*/

##############################################################################################



######################      Reading a secret from Azure Key Vault      ######################

data "azurerm_key_vault" "kv" {
  name                = "kv-narendera22"
  resource_group_name = "rg-vms"
}

data "azurerm_key_vault_secret" "appname" {
  name         = "appname"
  key_vault_id = data.azurerm_key_vault.kv.id
}

output "appname" {
  value = data.azurerm_key_vault_secret.appname.value
  sensitive = true
}

##############################################################################################

#Create a RG with module
module "resource-group" {
  source = "../../modules/services/web-cluster"
  region = "northeurope"
}

/*
# Create a resource group
resource "azurerm_resource_group" "rg-dev" {
  name     = "rg-dev"
  location = "North Europe"
}

resource "azurerm_virtual_network" "vnet-dev" {
  name                = "vnet-dev"
  resource_group_name = azurerm_resource_group.rg-dev.name
  location            = azurerm_resource_group.rg-dev.location
  address_space       = ["10.123.0.0/16"]
}

resource "azurerm_subnet" "sub-dev" {
  name                 = "sub-dev"
  resource_group_name  = azurerm_resource_group.rg-dev.name
  virtual_network_name = azurerm_virtual_network.vnet-dev.name
  address_prefixes     = ["10.123.1.0/24"]
}

resource "azurerm_network_security_group" "nsg-dev" {
  name                = "nsg-dev"
  location            = azurerm_resource_group.rg-dev.location
  resource_group_name = azurerm_resource_group.rg-dev.name
  tags = {
    environment = "Terraform Demo"
  }
}
resource "azurerm_network_security_rule" "dev-nsg-rule" {
  name                        = "dev-nsg-rule"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.rg-dev.name
  network_security_group_name = azurerm_network_security_group.nsg-dev.name
}

resource "azurerm_subnet_network_security_group_association" "sub-nsg-association" {
  subnet_id                 = azurerm_subnet.sub-dev.id
  network_security_group_id = azurerm_network_security_group.nsg-dev.id
}

resource "azurerm_public_ip" "pip-dev" {
  name                = "pip-dev"
  location            = azurerm_resource_group.rg-dev.location
  resource_group_name = azurerm_resource_group.rg-dev.name
  allocation_method   = "Dynamic"
  tags = {
    environment = "Terraform Demo"
  }
}

resource "azurerm_network_interface" "nic-dev" {
  name                = "nic-dev"
  location            = azurerm_resource_group.rg-dev.location
  resource_group_name = azurerm_resource_group.rg-dev.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.sub-dev.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pip-dev.id
  }
  tags = {
    environment = "Terraform Demo"
  }
}


resource "azurerm_linux_virtual_machine" "vm-dev" {
  name                = "vm-dev"
  resource_group_name = azurerm_resource_group.rg-dev.name
  location            = azurerm_resource_group.rg-dev.location
  size                = "Standard_B1s"
  admin_username      = "azureuser"
  network_interface_ids = [
    azurerm_network_interface.nic-dev.id,
  ]

  custom_data = filebase64("customdata.tpl")

  admin_ssh_key {
    username   = "azureuser"
    public_key = file("~/.ssh/devazurekey.pub")
  }
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }
  source_image_reference {
    publisher = "Canonical"
    offer     = "UbuntuServer"
    sku       = "18.04-LTS"
    version   = "latest"
  }

  provisioner "local-exec" {
    command = templatefile("${var.host_os}-ssh-script.tpl", {
      hostname     = self.public_ip_address,
      user         = "azureuser",
      identityfile = "~/.ssh/devazurekey",
    })
    interpreter = ["PowerShell", "-Command"]
  }
}

data "azurerm_public_ip" "pip-dev" {
  name                = azurerm_public_ip.pip-dev.name
  resource_group_name = azurerm_resource_group.rg-dev.name
}

output "public_ip_address" {
  value = "${azurerm_linux_virtual_machine.vm-dev.name} public IP address: ${data.azurerm_public_ip.pip-dev.ip_address}"
}
*/