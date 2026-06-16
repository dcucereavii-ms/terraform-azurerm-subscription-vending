###############################################################################
# Section toggles — each section is fully opt-in.
#
# IMPORTANT: do NOT enable both sections in the same workspace/module call.
# Vending operates at billing scope (subscription is unknown until applied);
# RP registration requires an azurerm provider already pinned to a known
# subscription_id. Run them in separate workspaces:
#   - org workspace            : enable_vend = true,  enable_rp_registration = false
#   - per-sub workspace        : enable_vend = false, enable_rp_registration = true
###############################################################################
variable "enable_vend" {
  description = "Create a new Azure subscription (azurerm_subscription), associate it with a management group, grant Owner role(s), and optionally configure a monthly budget."
  type        = bool
  default     = false
}

variable "enable_rp_registration" {
  description = "Register Microsoft.* resource providers on `var.subscription_id`. Use only when the caller's azurerm provider is pinned to that subscription."
  type        = bool
  default     = false
}

###############################################################################
# Shared identity / context
###############################################################################
variable "sub_alias" {
  description = "Short, stable alias for the subscription. Used in resource naming and tags."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]{0,30}[a-z0-9])?$", var.sub_alias))
    error_message = "sub_alias must be lowercase alphanumeric/hyphen, 1-32 chars."
  }
}

variable "subscription_id" {
  description = "GUID of the target subscription. Required when `enable_rp_registration = true`. Ignored when only `enable_vend = true` (the module outputs the newly vended subscription_id instead)."
  type        = string
  default     = null
}

variable "subscription_tags" {
  description = "Tags applied to the vended subscription (vend section only)."
  type        = map(string)
  default     = {}
}

###############################################################################
# 1. Vending (enable_vend = true)
###############################################################################
variable "subscription_display_name" {
  description = "Friendly name shown in the portal for the vended subscription."
  type        = string
  default     = null
}

variable "billing_scope_id" {
  description = "Full billing scope resource ID under which the subscription is created (e.g. /providers/Microsoft.Billing/billingAccounts/.../enrollmentAccounts/...)."
  type        = string
  default     = null
}

variable "management_group_id" {
  description = "Full management group resource ID the vended subscription is associated with."
  type        = string
  default     = null
}

variable "workload" {
  description = "Subscription workload type."
  type        = string
  default     = "Production"
  validation {
    condition     = contains(["Production", "DevTest"], var.workload)
    error_message = "workload must be Production or DevTest."
  }
}

variable "owner_principal_ids" {
  description = "Principal object IDs granted Owner (or `var.owner_role_definition_name`) at the new subscription scope."
  type        = list(string)
  default     = []
}

variable "owner_role_definition_name" {
  description = "Role granted to each principal in `owner_principal_ids`."
  type        = string
  default     = "Owner"
}

variable "budget_amount" {
  description = "Monthly budget amount in the billing currency. null disables the budget."
  type        = number
  default     = null
}

variable "budget_contact_emails" {
  description = "Email addresses notified at 80%% and 100%% of `budget_amount`."
  type        = list(string)
  default     = []
}

###############################################################################
# 2. RP registration (enable_rp_registration = true)
###############################################################################
variable "providers_to_register" {
  description = "Set of Microsoft.* resource provider namespaces to register on `var.subscription_id`."
  type        = set(string)
  default     = []
  validation {
    condition = alltrue([
      for p in var.providers_to_register : can(regex("^Microsoft\\.[A-Za-z0-9]+$", p))
    ])
    error_message = "Each entry must be Microsoft.<Name>."
  }
}
