variable "postgresql_server" {

}
# 1. PostgreSQL Flexible Server
resource "azurerm_postgresql_flexible_server" "postgresql" {
  for_each = var.postgresql_server

  name                          = each.value.name
  resource_group_name           = each.value.rg-name
  location                      = each.value.rg-location
  version                       = each.value.version
  public_network_access_enabled = each.value.public_network_access_enabled
  administrator_login           = each.value.administrator_login
  administrator_password        = each.value.administrator_password
  sku_name                      = each.value.sku_name
  zone                          = each.value.zone
  storage_mb                    = each.value.storage_mb
}
#2. Allow pgcrypto extension
resource "azurerm_postgresql_flexible_server_configuration" "extensions" {
  for_each = var.postgresql_server

  name      = "azure.extensions"
  server_id = azurerm_postgresql_flexible_server.postgresql[each.key].id
  value     = "PGCRYPTO"
}
# 3. PostgreSQL Database
resource "azurerm_postgresql_flexible_server_database" "database" {
  for_each = var.postgresql_server

  name      = each.value.db-name
  server_id = azurerm_postgresql_flexible_server.postgresql[each.key].id

  charset   = "UTF8"
  collation = "en_US.utf8"
}
# 4. PostgreSQL Firewall Rule
resource "azurerm_postgresql_flexible_server_firewall_rule" "fwrule" {
  for_each         = var.postgresql_server
  name             = each.value.firewall_rule_name
  server_id        = azurerm_postgresql_flexible_server.postgresql[each.key].id
  start_ip_address = each.value.start_ip_address
  end_ip_address   = each.value.end_ip_address

}