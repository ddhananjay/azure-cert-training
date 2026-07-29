# Modular ARM Deployment: RG + VNet/Subnet + VM

## Files
- `main.json` — subscription-scope template. Creates the resource group, then calls the two modules as linked deployments.
- `network.json` — resource-group-scope module. VNet + subnet. Outputs `subnetId`.
- `vm.json` — resource-group-scope module. Public IP + NIC + VM, takes `subnetId` as input.
- `main.parameters.json` — sample parameter values.

## Why this shape
`main.json` deploys at **subscription** scope so it can create the resource group itself.
Each nested `Microsoft.Resources/deployments` resource then targets that resource group
and points at a separate template file via `templateLink.uri`, so network and compute
stay in their own files and can be versioned/tested independently. `vmDeployment`
depends on `networkDeployment` and consumes its `subnetId` output.

## Linked templates need a URI
`templateLink.uri` must be reachable by Azure Resource Manager at deploy time — a local
relative path won't work. Pick one:

**Option A — GitHub (simplest for testing)**
Push `network.json` and `vm.json` to a repo, then set `_artifactsLocation` to the raw
content base URL, e.g.
`https://raw.githubusercontent.com/<org>/<repo>/main/arm-modular/`
Leave `_artifactsLocationSasToken` empty.

**Option B — Storage account (typical for production)**
```bash
az storage account create -n <storageacct> -g <staging-rg> -l eastus --sku Standard_LRS
az storage container create --account-name <storageacct> -n templates --public-access off

az storage blob upload-batch -d templates --account-name <storageacct> -s ./arm-modular \
  --pattern "*.json" --account-key <key>

end=$(date -u -d "+2 hours" '+%Y-%m-%dT%H:%MZ')
sas=$(az storage container generate-sas --account-name <storageacct> -n templates \
  --permissions r --expiry $end --account-key <key> -o tsv)
```
Set `_artifactsLocation` to `https://<storageacct>.blob.core.windows.net/templates/`
and `_artifactsLocationSasToken` to `?<sas>`.

**Option C — Template Specs (no hosting needed, recommended long-term)**
Publish `network.json` and `vm.json` as versioned Template Specs, then reference them by
resource ID instead of URI in `main.json`'s `templateLink` (`"id": "<templateSpecVersionId>"`).
This avoids SAS tokens entirely and gives you versioning/RBAC on the modules themselves.

## Deploy (Azure CLI)
```bash
az login
az account set --subscription "<subscription-id>"

az deployment sub create \
  --location eastus \
  --template-file main.json \
  --parameters main.parameters.json \
  --parameters adminPasswordOrKey="<your-secret>" \
               _artifactsLocation="https://raw.githubusercontent.com/<org>/<repo>/main/arm-modular/"
```

## Deploy (PowerShell)
```powershell
Connect-AzAccount
Select-AzSubscription -SubscriptionId "<subscription-id>"

New-AzSubscriptionDeployment `
  -Location "eastus" `
  -TemplateFile "main.json" `
  -TemplateParameterFile "main.parameters.json" `
  -adminPasswordOrKey (ConvertTo-SecureString "<your-secret>" -AsPlainText -Force) `
  -_artifactsLocation "https://raw.githubusercontent.com/<org>/<repo>/main/arm-modular/"
```

## Notes
- Set `authenticationType` to `sshPublicKey` and pass your public key as
  `adminPasswordOrKey` for SSH-based Linux auth instead of a password.
- Adjust `imageReference` in `vm.json` for a different OS/image.
- If you'd rather not deal with linked-template hosting at all, the same three files can
  be merged into one template using nested (`"template": {...}` inline) deployments — ask
  and I'll convert it.
