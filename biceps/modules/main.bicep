targetScope = 'subscription'

@description('Name of the resource group to create')
param resourceGroupName string

@description('Azure region')
param location string = deployment().location

@description('Name of the virtual network')
param vnetName string = 'vnet-main'

@description('Address space for the VNet')
param vnetAddressPrefix string = '10.0.0.0/16'

@description('Name of the subnet')
param subnetName string = 'subnet-vm'

@description('Address prefix for the subnet')
param subnetAddressPrefix string = '10.0.1.0/24'

@description('Name of the virtual machine')
param vmName string = 'vm-app01'

@description('VM size')
param vmSize string = 'Standard_B2s'

@description('Admin username for the VM')
param adminUsername string

@secure()
@description('Admin password or SSH public key, depending on authenticationType')
param adminPasswordOrKey string

@allowed([
  'password'
  'sshPublicKey'
])
param authenticationType string = 'password'

resource rg 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: resourceGroupName
  location: location
}

module networkModule 'network.bicep' = {
  name: 'networkDeployment'
  scope: rg
  params: {
    location: location
    vnetName: vnetName
    vnetAddressPrefix: vnetAddressPrefix
    subnetName: subnetName
    subnetAddressPrefix: subnetAddressPrefix
  }
}

module vmModule 'vm.bicep' = {
  name: 'vmDeployment'
  scope: rg
  params: {
    location: location
    vmName: vmName
    vmSize: vmSize
    adminUsername: adminUsername
    adminPasswordOrKey: adminPasswordOrKey
    authenticationType: authenticationType
    subnetId: networkModule.outputs.subnetId
  }
}

output resourceGroupName string = resourceGroupName
output vmName string = vmName
output publicIpAddress string = vmModule.outputs.publicIpAddress
