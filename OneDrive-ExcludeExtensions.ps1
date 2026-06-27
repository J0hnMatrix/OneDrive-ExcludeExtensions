# 1. Définir les chemins du script, de la configuration et de OneDrive
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$ConfigFile = Join-Path $ScriptDir "extensions.txt"
$OdIgnorePath = "$env:LOCALAPPDATA\Microsoft\OneDrive\settings\Personal\odignore.txt"

# 2. Contrôle de présence du fichier extensions.txt
if (-not (Test-Path $ConfigFile)) {
    Write-Error "Erreur : Le fichier de configuration '$ConfigFile' est introuvable."
    Write-Host "Veuillez créer ce fichier à côté du script et y ajouter vos extensions (une par ligne)."
    exit
}

# 3. Lecture du fichier et filtrage (ignore les lignes vides et les commentaires)
$Extensions = Get-Content $ConfigFile | Where-Object { $_ -match "\S" -and $_ -notlike "#*" }

# Contrôle si le fichier est vide ou ne contient aucune extension valide
if ($null -eq $Extensions -or $Extensions.Count -eq 0) {
    Write-Warning "Attention : Le fichier '$ConfigFile' existe mais il est vide ou ne contient aucune règle valide."
    exit
}

# 4. Récupération universelle du chemin de OneDrive.exe
$OneDriveExe = $null
$OneDriveProcess = Get-Process -Name "OneDrive" -ErrorAction SilentlyContinue

if ($OneDriveProcess) {
    $OneDriveExe = $OneDriveProcess.Path
    Write-Host "Chemin OneDrive détecté via le processus actif : $OneDriveExe"
} else {
    Write-Host "OneDrive n'est pas en cours d'exécution. Recherche de l'exécutable sur le disque..."
    $StandardPaths = @(
        "$env:ProgramFiles\Microsoft OneDrive\OneDrive.exe",
        "${env:ProgramFiles(x86)}\Microsoft OneDrive\OneDrive.exe",
        "$env:LOCALAPPDATA\Microsoft\OneDrive\OneDrive.exe"
    )
    foreach ($Path in $StandardPaths) {
        if (Test-Path $Path) { $OneDriveExe = $Path; break }
    }
}

if ($null -eq $OneDriveExe) {
    Write-Error "Impossible de localiser OneDrive.exe sur cette machine."
    exit
}

# 5. Fermeture propre si le processus tournait
if ($OneDriveProcess) {
    Write-Host "Envoi du signal d'arrêt à OneDrive..."
    Start-Process $OneDriveExe -ArgumentList "/shutdown" -Wait
}

# 6. Mise à jour du fichier odignore.txt
if (Test-Path $OdIgnorePath) {
    $CurrentContent = Get-Content $OdIgnorePath
    foreach ($Ext in $Extensions) {
        # Nettoyage des espaces ou des guillemets éventuels
        $CleanExt = $Ext.Trim().Trim('"').Trim("'")
        if ($CurrentContent -notcontains $CleanExt) {
            Add-Content -Path $OdIgnorePath -Value $CleanExt
            Write-Host "Ajout de l'exclusion : $CleanExt"
        }
    }
} else {
    $TargetDir = Split-Path $OdIgnorePath
    if (-not (Test-Path $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir -Force | Out-Null }
    
    # Nettoyage de la liste avant création du fichier
    $CleanExtensions = foreach ($Ext in $Extensions) { $Ext.Trim().Trim('"').Trim("'") }
    $CleanExtensions | Set-Content $OdIgnorePath
    Write-Host "Création du fichier odignore.txt avec vos extensions."
}

# 7. Relance immédiate en arrière-plan
Write-Host "Relance éclair de OneDrive..."
Start-Process $OneDriveExe -ArgumentList "/background"

Write-Host "Terminé ! Les extensions ont été importées et appliquées."