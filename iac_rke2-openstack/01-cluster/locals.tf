locals {
  private_key_base64 = base64encode(file(var.os_private_key_path)) 
}