# 1. Importation des données depuis le fichier CSV
$csvPath = "C:\Sources\users.csv"

if (Test-Path $csvPath) {
    $csvData = Import-Csv -Path $csvPath -Delimiter "," -Encoding UTF8
} else {
    Write-Error "Le fichier $csvPath est introuvable."
    return
}

# 2. Configuration sécurisée du mot de passe
if ($null -eq $globalPassword) {
    $globalPassword = Read-Host "Entrez le mot de passe temporaire pour les nouveaux utilisateurs" -AsSecureString
}
$password = $globalPassword

# --- DÉBUT DE LA BOUCLE (Manquante dans votre version) ---
foreach ($row in $csvData) {
    # Extraction et nettoyage des données du CSV
    $nom = $row.nom.Trim()
    $prenom = $row.prenom.Trim()
    $samAccountName = ($prenom.Substring(0,1) + $nom).ToLower().Replace(" ", "")
    $displayName = "$prenom $nom"
    $userPrincipalName = "$samAccountName@laplateforme.io"

    # 3. Création de l'utilisateur s'il n'existe pas
    if (-not (Get-ADUser -Filter "SamAccountName -eq '$samAccountName'")) {
        Write-Host "Création de l'utilisateur : $displayName" -ForegroundColor Cyan
        
        New-ADUser -Name $displayName `
                   -SamAccountName $samAccountName `
                   -UserPrincipalName $userPrincipalName `
                   -DisplayName $displayName `
                   -Surname $nom `
                   -GivenName $prenom `
                   -AccountPassword $password `
                   -ChangePasswordAtLogon $true `
                   -Enabled $true
    }

    # 4. Gestion des groupes (boucle sur les colonnes groupe1 à groupe6)
    for ($i = 1; $i -le 6; $i++) {
        $columnName = "groupe$i"
        $groupName = $row.$columnName
        
        if (-not [string]::IsNullOrWhiteSpace($groupName)) {
            $groupName = $groupName.Trim()

            # Créer le groupe s'il n'existe pas encore
            if (-not (Get-ADGroup -Filter "Name -eq '$groupName'")) {
                Write-Host "Création du groupe : $groupName" -ForegroundColor Yellow
                New-ADGroup -Name $groupName -GroupCategory Security -GroupScope Global
            }

            # Ajouter l'utilisateur au groupe
            Add-ADGroupMember -Identity $groupName -Members $samAccountName -ErrorAction SilentlyContinue
        }
    }
} # --- FIN DE LA BOUCLE ---

Write-Host "`nImportation terminée avec succès !" -ForegroundColor Green