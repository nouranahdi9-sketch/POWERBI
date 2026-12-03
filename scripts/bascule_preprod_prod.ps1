# Bascule des sources du modèle Process Time Analyses_TEST : preprod -> PROD (ou retour avec -Retour).
#
# Utilisation (PowerShell, depuis le dossier du dépôt, Power BI Desktop FERMÉ) :
#   .\scripts\bascule_preprod_prod.ps1            -> passe les 32 tables de la preprod à la PROD
#   .\scripts\bascule_preprod_prod.ps1 -Retour    -> revient à la preprod
#
# Si PowerShell refuse de lancer le script : lancer d'abord
#   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
#
# Ce que le script remplace dans les fichiers .tmdl du modèle :
#   - serveur et chemin Databricks (adb-5761... preprod -> adb-6120... PROD) ;
#   - catalogue mal_maite_bi_preprd -> mal_maite_bi_prd.
# Les fichiers gardent leur encodage (UTF-8 sans BOM) et leurs fins de ligne.

param([switch]$Retour)

$modele = Join-Path $PSScriptRoot "..\Process Time Analyses_TEST.SemanticModel\definition"

$preprod = @{
    Serveur   = '"adb-5761093891575298.18.azuredatabricks.net", "sql/protocolv1/o/5761093891575298/0612-144800-uikjvj67"'
    Catalogue = 'mal_maite_bi_preprd'
}
$prod = @{
    Serveur   = '"adb-6120597545375074.14.azuredatabricks.net", "/sql/1.0/warehouses/02983fe27612f7ca"'
    Catalogue = 'mal_maite_bi_prd'
}

if ($Retour) { $de = $prod; $vers = $preprod; $sens = "PROD -> preprod" }
else         { $de = $preprod; $vers = $prod; $sens = "preprod -> PROD" }

$utf8 = New-Object System.Text.UTF8Encoding($false)
$nbFichiers = 0

Get-ChildItem -Path $modele -Recurse -Filter *.tmdl | ForEach-Object {
    $texte = [System.IO.File]::ReadAllText($_.FullName, $utf8)
    if ($texte.Contains($de.Serveur)) {
        # Catalogue : Name="mal_maite_bi_preprd" et la variable mal_maite_bi_preprd_Database
        $nouveau = $texte.Replace($de.Serveur, $vers.Serveur)
        $nouveau = $nouveau.Replace('"' + $de.Catalogue + '"', '"' + $vers.Catalogue + '"')
        $nouveau = $nouveau.Replace($de.Catalogue + '_Database', $vers.Catalogue + '_Database')
        [System.IO.File]::WriteAllText($_.FullName, $nouveau, $utf8)
        $nbFichiers++
        Write-Host "  modifié : $($_.Name)"
    }
}

Write-Host ""
Write-Host "Bascule $sens : $nbFichiers table(s) modifiée(s) (attendu : 32)."

# Contrôle : il ne doit plus rester aucune trace de l'ancien environnement
$reste = Get-ChildItem -Path $modele -Recurse -Filter *.tmdl |
    Select-String -SimpleMatch -Pattern $de.Serveur, ('"' + $de.Catalogue + '"')
if ($reste) {
    Write-Host "ATTENTION : il reste des références à l'ancien environnement :" -ForegroundColor Red
    $reste | ForEach-Object { Write-Host "  $($_.Filename) ligne $($_.LineNumber)" }
} else {
    Write-Host "Contrôle OK : plus aucune référence à l'ancien environnement." -ForegroundColor Green
}
