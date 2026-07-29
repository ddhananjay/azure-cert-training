# Modular Bicep Deployment: RG + VNet/Subnet + VM

## Files
- `main.bicep` — subscription-scope. Creates the resource group, then calls the two modules below.
- `network.bicep` — VNet + subnet module. Outputs `subnetId`.
- `vm.bicep` — public IP + NIC + VM module. Takes `subnetId` as input.
- `main.bicepparam` — parameter values (Bicep's typed parameter file format).

## Why Bicep is simpler here than raw ARM
Modules just reference each other by **relative file path**
(`module networkModule 'network.bicep' = {...}`). No `templateLink.uri`, no hosting on
GitHub/storage/Template Specs, no SAS tokens — the Bicep CLI resolves and compiles all
three files together into one ARM deployment at build/deploy time. Same architecture as
the ARM version (subscription scope → creates RG → two scoped module calls, VM module
depends on network module via `networkModule.outputs.subnetId`), just far less
plumbing.

## Deploy (Azure CLI)
```bash
az login
az account set --subscription "<subscription-id>"

az deployment sub create \
  --location eastus \
  --template-file main.bicep \
  --parameters main.bicepparam \
  --parameters adminPasswordOrKey='<your-secret>'
```

## Deploy (PowerShell)
```powershell
Connect-AzAccount
Select-AzSubscription -SubscriptionId "<subscription-id>"

New-AzSubscriptionDeployment `
  -Location "eastus" `
  -TemplateFile "main.bicep" `
  -TemplateParameterFile "main.bicepparam" `
  -adminPasswordOrKey (ConvertTo-SecureString "<your-secret>" -AsPlainText -Force)
```

## Optional: compile to ARM JSON
If you ever need the underlying ARM JSON (e.g. for a pipeline that only accepts ARM):
```bash
az bicep build --file main.bicep
```
This produces `main.json` with the modules inlined automatically.

## Notes
- Keep secrets out of `main.bicepparam` — pass `adminPasswordOrKey` via `--parameters` on
  the command line, a pipeline secret variable, or `Get-Credential` in PowerShell, not
  committed to source control.
- Switch `authenticationType` to `sshPublicKey` and pass your public key as
  `adminPasswordOrKey` for SSH-based Linux auth.
- `az bicep --version` should be recent (Bicep CLI ships with Azure CLI ≥ 2.20, but run
  `az bicep upgrade` if module resolution acts up).
