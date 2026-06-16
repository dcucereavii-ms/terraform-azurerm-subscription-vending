# terraform-azurerm-subscription-vending

Flat module that vends an Azure subscription **or** registers Microsoft.* resource providers on an existing subscription.

## Sections

| Toggle | What it does | Where to call it |
|---|---|---|
| `enable_vend` | Creates `azurerm_subscription`, associates it with an MG, grants Owner role(s), optional monthly budget. Runs at **billing scope**. | Org-level workspace (one place that vends all subs). |
| `enable_rp_registration` | Registers `Microsoft.*` resource providers on `var.subscription_id`. | Per-subscription workspace (azurerm provider pinned to that sub). |

> ⚠️ **Do not enable both sections in the same workspace call.** Vending runs against billing scope before the subscription exists; RP registration needs a provider pinned to a known `subscription_id`. They live in the same module for cohesion but are intended for different stages.

## Usage

### Org workspace (vending)

```hcl
module "vending" {
  source  = "app.terraform.io/diana-igm-sandbox/subscription-vending/azurerm"
  version = "~> 0.1.0"

  for_each = var.subscriptions_to_vend

  enable_vend = true

  sub_alias                 = each.key
  subscription_display_name = each.value.display_name
  billing_scope_id          = each.value.billing_scope_id
  management_group_id       = each.value.management_group_id
  workload                  = each.value.workload
  owner_principal_ids       = each.value.owner_principal_ids
  budget_amount             = each.value.budget_amount
  budget_contact_emails     = var.budget_contact_emails
  subscription_tags         = each.value.tags
}
```

### Per-sub workspace (provider registration)

```hcl
module "rps" {
  source  = "app.terraform.io/diana-igm-sandbox/subscription-vending/azurerm"
  version = "~> 0.1.0"

  enable_rp_registration = true

  sub_alias       = var.sub_alias
  subscription_id = data.terraform_remote_state.org.outputs.subscription_ids[var.sub_alias]
  providers_to_register = [
    "Microsoft.Compute",
    "Microsoft.Storage",
    "Microsoft.Network",
    "Microsoft.RecoveryServices",
  ]
}
```

## Inputs / Outputs

See `variables.tf` and `outputs.tf`.
