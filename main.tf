###############################################################################
# terraform-azurerm-subscription-vending
#
# Flat module that consolidates the former monorepo sub-modules:
#   - subscription-vending  (creates azurerm_subscription, MG assoc, Owner, budget)
#   - provider-registration (registers Microsoft.* resource providers in-sub)
#
# Each section is OPT-IN via a top-level `enable_*` toggle and they are
# intended to be used in DIFFERENT workspaces (see variables.tf for why).
###############################################################################

locals {
  base_tags      = merge(var.subscription_tags, { sub_alias = var.sub_alias })
  budget_enabled = var.enable_vend && var.budget_amount != null && length(var.budget_contact_emails) > 0
}

############################
# 1. Vending
############################
resource "azurerm_subscription" "vended" {
  count = var.enable_vend ? 1 : 0

  subscription_name = coalesce(var.subscription_display_name, var.sub_alias)
  alias             = var.sub_alias
  billing_scope_id  = var.billing_scope_id
  workload          = var.workload
  tags              = local.base_tags
}

resource "azurerm_management_group_subscription_association" "this" {
  count = var.enable_vend ? 1 : 0

  management_group_id = var.management_group_id
  subscription_id     = "/subscriptions/${azurerm_subscription.vended[0].subscription_id}"
}

resource "azurerm_role_assignment" "owner" {
  for_each = var.enable_vend ? toset(var.owner_principal_ids) : []

  scope                = "/subscriptions/${azurerm_subscription.vended[0].subscription_id}"
  role_definition_name = var.owner_role_definition_name
  principal_id         = each.value

  depends_on = [azurerm_management_group_subscription_association.this]
}

resource "azurerm_consumption_budget_subscription" "this" {
  count = local.budget_enabled ? 1 : 0

  name            = substr(lower(replace(var.sub_alias, "_", "-")), 0, 63)
  subscription_id = "/subscriptions/${azurerm_subscription.vended[0].subscription_id}"
  amount          = var.budget_amount
  time_grain      = "Monthly"

  time_period {
    start_date = formatdate("YYYY-MM-01'T'00:00:00Z", timestamp())
  }

  notification {
    enabled        = true
    operator       = "GreaterThan"
    threshold      = 80
    contact_emails = var.budget_contact_emails
  }

  notification {
    enabled        = true
    operator       = "GreaterThan"
    threshold      = 100
    contact_emails = var.budget_contact_emails
  }
}

############################
# 2. Resource provider registrations
############################
resource "azurerm_resource_provider_registration" "this" {
  for_each = var.enable_rp_registration ? var.providers_to_register : []

  name = each.value

  timeouts {
    create = "30m"
    delete = "30m"
    read   = "5m"
  }
}
