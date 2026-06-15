# ==========================================
# INFRAESTRUTURA AZURE (LADO DA VPN)
# ==========================================

# 1. Grupo de Recursos
resource "azurerm_resource_group" "rg_techstock" {
  name     = "rg-techstock-cristiano"
  location = "East US"
}

# 2. VNet (A "VPC" da Azure)
resource "azurerm_virtual_network" "vnet_techstock" {
  name                = "vnet-techstock-cristiano"
  location            = azurerm_resource_group.rg_techstock.location
  resource_group_name = azurerm_resource_group.rg_techstock.name
  address_space       = ["192.168.0.0/16"]
}

# 3. Sub-rede para o Gateway de VPN (Nome obrigatório: GatewaySubnet)
resource "azurerm_subnet" "gateway_subnet" {
  name                 = "GatewaySubnet"
  resource_group_name  = azurerm_resource_group.rg_techstock.name
  virtual_network_name = azurerm_virtual_network.vnet_techstock.name
  address_prefixes     = ["192.168.1.0/24"]
}

# 4. Sub-rede para as Máquinas Virtuais da Azure
resource "azurerm_subnet" "subnet_azure_backend" {
  name                 = "sub-azure-backend-cristiano"
  resource_group_name  = azurerm_resource_group.rg_techstock.name
  virtual_network_name = azurerm_virtual_network.vnet_techstock.name
  address_prefixes     = ["192.168.2.0/24"]
}

# 5. IP Público para o Gateway da Azure
resource "azurerm_public_ip" "pip_azure_gateway" {
  name                = "pip-azure-gateway-cristiano"
  location            = azurerm_resource_group.rg_techstock.location
  resource_group_name = azurerm_resource_group.rg_techstock.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

# 6. Gateway de Rede Virtual (VPN)
resource "azurerm_virtual_network_gateway" "azure_vnet_gateway" {
  name                = "vgw-azure-cristiano"
  location            = azurerm_resource_group.rg_techstock.location
  resource_group_name = azurerm_resource_group.rg_techstock.name

  type     = "Vpn"
  vpn_type = "RouteBased"

  active_active = false
  enable_bgp    = false
  sku           = "VpnGw1"

  ip_configuration {
    name                          = "vnetGatewayConfig"
    public_ip_address_id          = azurerm_public_ip.pip_azure_gateway.id
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = azurerm_subnet.gateway_subnet.id
  }
}
