targetScope = 'subscription'

resource myresourceGroup 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: 'myResourceGroup'
  location: 'East US'
}


module child 'biceps/storage.bicep' = {
  name: 'childDeployment'
  scope: myresourceGroup
  params: {
    location: 'eastus'
    storageAccountPrefix: 'stg'
    storageAccountSku: 'Standard_LRS'
    stgNameStr: '0x1sdd'
  }
}
