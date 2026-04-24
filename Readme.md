# Déploiement Active Directory (Windows Server 2025)

## Objectif du Projet

Ce projet automatise la configuration d'un contrôleur de domaine sur un serveur Windows Server 2025.

1. Création du domaine `laplateforme.io`.
2. Peuplement automatique via un fichier CSV.

---

# Déploiement Active Directory (Windows Server 2025)

## 1. Prérequis

- **OS :** Windows Server 2025.
- **Réseau :** IP statique `192.168.1.200` / DNS `192.168.1.200`.

---

## 2. Installation et Promotion (Le serveur redémarrera)

```powershell
# Préparation
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
Add-DnsServerForwarder -IPAddress "8.8.8.8", "1.1.1.1" -PassThru
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools

# Promotion en Contrôleur de Domaine
$SafePassword = Read-Host "Entrez le mot de passe de secours AD (DSRM)" -AsSecureString

Install-ADDSForest `
 -DomainName "laplateforme.io" `
 -DomainNetbiosName "LAPLATEFORME" `
 -DomainMode WinThreshold `
 -ForestMode WinThreshold `
 -InstallDns:$true `
 -SafeModePassword $SafePassword `
 -Force:$true

## 3. Peuplement Automatique (À lancer APRES le redémarrage)

#Une fois reconnecté sur le domaine, exécutez ce script pour créer les utilisateurs :

 $csvPath = "C:\Sources\users.csv"
if (Test-Path $csvPath) {
    $csvData = Import-Csv -Path $csvPath -Delimiter "," -Encoding UTF8
} else {
    Write-Error "Le fichier $csvPath est introuvable."
    return
}

$password = Read-Host "Définissez le mot de passe temporaire pour les utilisateurs" -AsSecureString

foreach ($row in $csvData) {
    $nom = $row.nom.Trim()
    $prenom = $row.prenom.Trim()
    $samAccountName = ($prenom.Substring(0,1) + $nom).ToLower().Replace(" ", "")

    if (-not (Get-ADUser -Filter "SamAccountName -eq '$samAccountName'")) {
        New-ADUser -Name "$prenom $nom" `
                   -SamAccountName $samAccountName `
                   -AccountPassword $password `
                   -ChangePasswordAtLogon $true `
                   -Enabled $true
    }
}
```
