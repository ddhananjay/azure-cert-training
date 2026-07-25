targetScope = 'subscription'

resource myresourceGroup 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: 'myResourceGroup'
  location: 'East US'
}
