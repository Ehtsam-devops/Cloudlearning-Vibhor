provider "azurerm" {
  features {}
  subscription_id = "aadafe62-dd00-459f-8358-205667884a41"
}
resource "azurerm_resource_group" "ResourceGroup" {
  name     = "${var.prefix}-resourcegroup"
  location = var.location
}

resource "azurerm_network_security_group" "nsg1" {
  name                = "${var.prefix}-nsg-1"
  location            = var.location
  resource_group_name = azurerm_resource_group.ResourceGroup.name

  security_rule {
    name                       = "test123"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = {
    environment = "test-env"
  }
}
resource "azurerm_network_security_group" "nsg2" {
  name                = "${var.prefix}-nsg-2"
  location            = var.location
  resource_group_name = azurerm_resource_group.ResourceGroup.name

  security_rule {
    name                       = "test123"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }


  tags = {
    environment = "test-env"
  }
}

resource "azurerm_subnet_network_security_group_association" "nsg1_assoc" {
  count = 2 
  subnet_id                 = azurerm_subnet.subnets[count.index].id
  network_security_group_id = azurerm_network_security_group.nsg1.id
}

resource "azurerm_subnet_network_security_group_association" "nsg2_assoc" { 
  subnet_id                 = azurerm_subnet.subnets[2].id
  network_security_group_id = azurerm_network_security_group.nsg2.id
}

resource "azurerm_network_interface" "nic" {
  count               = 3
  name                = "${var.prefix}-nic-${count.index + 1}" #["test-env-nic-1","test-env-nic-2","test-env-nic-3"]
  location            = var.location
  resource_group_name = azurerm_resource_group.ResourceGroup.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnets[count.index].id
    private_ip_address_allocation = "Dynamic"
  }



}
resource "azurerm_virtual_network" "Vnet" {
  name                = "${var.prefix}-Vnet"
  location            = var.location
  address_space       = ["10.0.0.0/16"]
  resource_group_name = azurerm_resource_group.ResourceGroup.name
}
resource "azurerm_subnet" "subnets" {
  count                = var.subnet_count                          #3
  name                 = "${var.prefix}-subnet-${count.index + 1}" #["test-env-subnet-1","test-env-subnet-2","test-env-subnet-3"]
  resource_group_name  = azurerm_resource_group.ResourceGroup.name
  virtual_network_name = azurerm_virtual_network.Vnet.name
  address_prefixes     = ["10.0.${count.index + 1}.0/24"] # ["10.0.1.0/24","10.0.1.0/24","10.0.2.0/24"]
}


/*
resource "azurerm_virtual_machine" "VMs" {
count = 3
name = "${var.prefix}-VM-${count.index+1}"
location = var.location
vm_size = "Standard_DS1_V2"
admin_username = "Administrator"
admin_password = "Lifeofnaaz@11"
resource_group_name = azurerm_resource_group.ResourceGroup.name
network_interface_ids = [azurerm_network_interface.nic[count.index.id]]
storage_os_disk {
  
}




  
}*/