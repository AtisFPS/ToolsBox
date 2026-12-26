Add-Type -AssemblyName PresentationFramework

$msgTitle = "ToolsBox - STS2 SISR"
$dossier  = "C:\Windows\Temp"

# Verifie les droits administrateur
$identite  = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identite)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    [void][System.Windows.MessageBox]::Show("Relancez PowerShell en tant qu'administrateur.", $msgTitle)
    return
}

$choix = [System.Windows.MessageBox]::Show("Corriger les permissions de $dossier (erreurs 2502 et 2503) ?", $msgTitle, "YesNo", "Question")
if ($choix -ne "Yes") { return }

# Sauvegarde des permissions du dossier avant modification
$sauvegarde = "$env:USERPROFILE\permissions-temp-$(Get-Date -Format yyyyMMdd-HHmmss).txt"
icacls $dossier /save $sauvegarde | Out-Null

# 1. Proprietaire : groupe Administrateurs (SID valable quelle que soit la langue)
takeown /F $dossier /A | Out-Null

# 2. Controle total pour Administrateurs, Systeme et l'utilisateur courant
$utilisateur = $identite.User.Value
icacls $dossier /grant "*S-1-5-32-544:(OI)(CI)F" "*S-1-5-18:(OI)(CI)F" "*${utilisateur}:(OI)(CI)F" /C | Out-Null

if ($LASTEXITCODE -eq 0) {
    [System.Media.SystemSounds]::Asterisk.Play()
    $message = "Permissions corrigees. Relancez l'installation.`nSauvegarde : $sauvegarde"
} else {
    $message = "La correction a echoue (code $LASTEXITCODE)."
}
[void][System.Windows.MessageBox]::Show($message, $msgTitle)