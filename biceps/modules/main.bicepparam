using 'main.bicep'

param resourceGroupName = 'rg-demo-modular'
param location = 'eastus'

param vnetName = 'vnet-main'
param vnetAddressPrefix = '10.0.0.0/16'
param subnetName = 'subnet-vm'
param subnetAddressPrefix = '10.0.1.0/24'

param vmName = 'vm-app01'
param vmSize = 'Standard_B2s'
param adminUsername = 'azureuser'
// Pass this at deploy time instead of committing it: --parameters adminPasswordOrKey='<secret>'
param adminPasswordOrKey = ''
param authenticationType = 'password'
