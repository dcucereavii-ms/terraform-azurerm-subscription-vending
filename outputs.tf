output "subscription_id" {
  description = "GUID of the subscription. When `enable_vend = true` this is the newly created sub. Otherwise echoes `var.subscription_id`."
  value       = var.enable_vend ? azurerm_subscription.vended[0].subscription_id : var.subscription_id
}

output "subscription_resource_id" {
  description = "Full `/subscriptions/<guid>` resource ID of the subscription."
  value       = var.enable_vend ? "/subscriptions/${azurerm_subscription.vended[0].subscription_id}" : (var.subscription_id == null ? null : "/subscriptions/${var.subscription_id}")
}

output "management_group_association_id" {
  description = "ID of the MG <-> subscription association (vend section only)."
  value       = var.enable_vend ? azurerm_management_group_subscription_association.this[0].id : null
}

output "budget_id" {
  description = "ID of the monthly consumption budget, if created."
  value       = length(azurerm_consumption_budget_subscription.this) > 0 ? azurerm_consumption_budget_subscription.this[0].id : null
}

output "registered_provider_names" {
  description = "Set of Microsoft.* resource provider namespaces registered by this module."
  value       = var.enable_rp_registration ? var.providers_to_register : toset([])
}
