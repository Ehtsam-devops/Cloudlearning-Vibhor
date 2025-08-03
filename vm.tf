resource "azurerm_virtual_machine" "main" {
  count                 = 3
  name                  = "${var.prefix}-vm-${count.index + 1}" #test-env-vm-1,2,3
  location              = var.location                          #azurerm_resource_group.example.location
  resource_group_name   = azurerm_resource_group.ResourceGroup.name
  network_interface_ids = [azurerm_network_interface.nic[count.index].id] #[azurerm_network_interface.main.id]
  vm_size               = "Standard_B1s"

  # Uncomment this line to delete the OS disk automatically when deleting the VM
  delete_os_disk_on_termination = true

  # Uncomment this line to delete the data disks automatically when deleting the VM
  delete_data_disks_on_termination = true

  storage_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
  storage_os_disk {
    
    name              = "${var.prefix}-osdisk-vm-${count.index + 1}"
    caching           = "ReadWrite"
    create_option     = "FromImage"
    managed_disk_type = "Standard_LRS"
    #disk_size_gb = 60
    #storage_account_type = "Standard_lrs"
    #managed_disk_id = azurerm_managed_disk.os_disk[count.index].id #"Standard_LRS"
    
  }
  os_profile {
    computer_name  = "hostname"
    admin_username = "testadmin"
    admin_password = "Password1234!"
  }
  os_profile_linux_config {
    disable_password_authentication = false
  }
  tags = {
    environment = "staging"
  }
}