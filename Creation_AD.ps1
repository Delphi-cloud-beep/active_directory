# 1. Installation du role Active Directory Domain Services (AD DS)
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools


# 2. Installation de la nouvelle foret Active Directory
Install-ADDSForest `
    -DomainName "laplateforme.io" `
    -DomainNetbiosName "LAPLATEFORME" `
    -DomainMode WinThreshold `
    -ForestMode WinThreshold `
    -InstallDns:$true `
    -SafeModePassword "MyRemote2026!" `
    -Force:$true