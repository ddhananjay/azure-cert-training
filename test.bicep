@allowed(
  [
    'eastus'
    'eastus2'
  ]
)
param location string = 'eastus'
param storageAccountPrefix string = 'stg'
param storageAccountSku string = 'Standard_LRS'
param resourceGroupName string = 'myResourceGroup'
@minLength(3)
@maxLength(5)
param stgNameStr string
var storageAccountName = '${storageAccountPrefix}${stgNameStr}'

resource storageAccount 'Microsoft.Storage/storageAccounts@2021-09-01' = {
  name: storageAccountName
  location: location
  sku: {
    name: storageAccountSku
  }
  kind: 'StorageV2'
  properties: {
    accessTier: 'Hot'
  }
}
resource storageContainer 'Microsoft.Storage/storageAccounts/blobServices/containers@2021-09-01' = {
  name: '${storageAccount.name}/default/mycontainer'
  properties: {
    publicAccess: 'None'
  }
}
