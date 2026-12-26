[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# Script powershell etant une boite a outils permettant d'acce
# Tout téléchargement sera effectué dans un dossier temporaire $temp/

$host.UI.RawUI.WindowTitle = "ToolsBox - Powershell"

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Import-Module -Name PowerShellGet
Install-Module -Name WindowsDesktopBackground

Clear-Host
$temp = "$env:TEMP"
$scriptURL = "https://raw.githubusercontent.com/AtisFPS/WinTools/main/scripts"
$cdnURL = "https://raw.githubusercontent.com/AtisFPS/WinTools/main/upload"

#    Invoke-RestMethod -Uri $ScriptsPath | Invoke-Expression

function TestCacheGraphique {
    foreach ($fichier in "logo-tools.png", "background-tools.jpg", "banner-sanction.png") {
        $chemin = "$temp/$fichier"
        if (-not (Test-Path $chemin)) {
            try {
                (New-Object System.Net.WebClient).DownloadFile("$cdnURL/$fichier", $chemin)
            } catch {
                Write-Host "Erreur lors du téléchargement de $fichier."
            }
        }
    }
}

function EchoToolsBox {
    Clear-Host
    Write-Host ''
    Write-Host 'Tout telechargement sera effectue dans les dossier temporaire ou dans vos images '
    Write-Host ''
    Write-Host '                  $$$$$$$$`                  $$\           $$$$$$$\                      '
    Write-Host '                  \__$$  __|                 $$ |          $$  __$$\                     '
    Write-Host '                     $$ | $$$$$$\   $$$$$$\  $$ | $$$$$$$\ $$ |  $$ | $$$$$$\  $$\   $$\ '
    Write-Host '                     $$ |$$  __$$\ $$  __$$\ $$ |$$  _____|$$$$$$$\ |$$  __$$\ \$$\ $$  |'
    Write-Host '                     $$ |$$ /  $$ |$$ /  $$ |$$ |\$$$$$$\  $$  __$$\ $$ /  $$ | \$$$$  / '
    Write-Host '                     $$ |$$ |  $$ |$$ |  $$ |$$ | \____$$\ $$ |  $$ |$$ |  $$ | $$  $$<  '
    Write-Host '                     $$ |\$$$$$$  |\$$$$$$  |$$ |$$$$$$$  |$$$$$$$  |\$$$$$$  |$$  /\$$\ '
    Write-Host '                     \__| \______/  \______/ \__|\_______/ \_______/  \______/ \__/  \__|'
    Write-Host ''
    Write-Host ''
    Write-Host '--'
    Write-Host 'Certaines fonctions sont des scripts GitHub directement integrer dans cette tools box'
    Write-Host '--------------------------------------------------------------------------------------'
    Write-Host 'Made by Hugo SERRURE'
    Write-Host '--'
    Write-host 'Github : https://github.com/AtisFPS/ToolsBox'
    Write-Host 'https://www.hserrure.fr/'
    Write-Host '--'
    Write-Host 'Contact : hserrure@poupli.net'
    Write-Host '--'
}

function LancerScript($nom) {
    Invoke-RestMethod -Uri "$scriptURL/$nom" | Invoke-Expression
}
function Fix25022503     { LancerScript "Fix2502-2503.ps1" }
function wppChanger      { LancerScript "Change-Wallpaper.ps1" }
function PoupliWPP       { LancerScript "fond-poupli.net.ps1" }
function IPtools         { LancerScript "ip.ps1" }
function RepairSystem    { LancerScript "system-repair.ps1" }
function firewallfun     { LancerScript "firewall-status.ps1" }
function MultiInstall    { LancerScript "multi-install.ps1" }
function DebloatFunction { LancerScript "debloat-menu.ps1" }
function UtilsFunction   { LancerScript "utils-menu.ps1" }

function ResetSSHFunction {
    Remove-Item "$env:USERPROFILE\.ssh\known_hosts" -ErrorAction SilentlyContinue
}

function NouvelleFenetre($titre) {
    $form = New-Object System.Windows.Forms.Form
    $form.Text = $titre
    $form.ClientSize = New-Object System.Drawing.Size(400, 650)
    $form.StartPosition = "CenterScreen"
    $form.MinimumSize = New-Object System.Drawing.Size(360, 500)

    if (Test-Path "$temp/logo-tools.png") {
        $bitmap = New-Object System.Drawing.Bitmap "$temp/logo-tools.png"
        $form.Icon = [System.Drawing.Icon]::FromHandle($bitmap.GetHicon())
    }
    if (Test-Path "$temp/background-tools.jpg") {
        $form.BackgroundImage = [System.Drawing.Image]::FromFile("$temp/background-tools.jpg")
        $form.BackgroundImageLayout = "Stretch"
    }

    # Panneau qui repartit les boutons sur toute la fenetre
    $panneau = New-Object System.Windows.Forms.TableLayoutPanel
    $panneau.Dock = "Fill"
    $panneau.ColumnCount = 1
    [void]$panneau.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle("Percent", 100)))
    $panneau.Padding = New-Object System.Windows.Forms.Padding(30, 20, 30, 20)
    $panneau.BackColor = [System.Drawing.Color]::Transparent
    $form.Controls.Add($panneau)

    return $form, $panneau
}

function AjouterBouton($panneau, $texte, $action, $image) {
    $bouton = New-Object System.Windows.Forms.Button
    $bouton.Text = $texte
    $bouton.Dock = "Fill"
    $bouton.Margin = New-Object System.Windows.Forms.Padding(0, 5, 0, 5)
    $bouton.BackColor = [System.Drawing.Color]::White
    $bouton.ForeColor = [System.Drawing.Color]::Black
    if ($image -and (Test-Path $image)) {
        $bouton.BackgroundImage = [System.Drawing.Image]::FromFile($image)
        $bouton.BackgroundImageLayout = "Stretch"
    }
    $bouton.Add_Click($action)
    $panneau.Controls.Add($bouton)
}

# Donne la meme hauteur a chaque ligne : les boutons suivent la taille de la fenetre
function AjusterLignes($panneau) {
    $nombre = $panneau.Controls.Count
    $panneau.RowCount = $nombre
    $panneau.RowStyles.Clear()
    for ($i = 0; $i -lt $nombre; $i++) {
        [void]$panneau.RowStyles.Add((New-Object System.Windows.Forms.RowStyle("Percent", (100 / $nombre))))
    }
}

function Win11CustomFunction {
    TestCacheGraphique
    $form, $panneau = NouvelleFenetre "Windows 11 - Customisation"

    AjouterBouton $panneau "Fond d'ecran - Poupli.net" { PoupliWPP }
    AjouterBouton $panneau "Retrouver l'ancien clic droit sous Win11" {
        reg add "HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32" /f /ve
    }
    AjouterBouton $panneau "Quitter" { $this.FindForm().Close() }

    AjusterLignes $panneau
    [void]$form.ShowDialog()
}

function FenetreGraphique {
    EchoToolsBox
    $form, $panneau = NouvelleFenetre "ToolsBox - Menu Principal"
    $banniere = "$temp/banner-sanction.png"

    AjouterBouton $panneau "Outils d'administration Windows" { UtilsFunction }
    AjouterBouton $panneau "Debloat Windows" { DebloatFunction }
    AjouterBouton $panneau "MultiInstall" { MultiInstall }
    AjouterBouton $panneau "Fix Erreur 2502 et 2503" { Fix25022503 }
    AjouterBouton $panneau "Customisation de Windows 11" { Win11CustomFunction }
    AjouterBouton $panneau "Reparer Windows" { RepairSystem }
    <#AjouterBouton $panneau "Lancer le script de sanction - BTS Rapide" {
        Invoke-RestMethod https://sanction.poupli.net/rapide.ps1 | Invoke-Expression
    } $banniere
    AjouterBouton $panneau "Lancer le script de sanction - BTS Graphique" {
        Invoke-RestMethod https://sanction.poupli.net/graphique.ps1 | Invoke-Expression
    } $banniere
    #>
    AjouterBouton $panneau "Quitter" { $this.FindForm().Close() }

    Write-Host "Boutons crees : $($panneau.Controls.Count)"
    AjusterLignes $panneau
    [void]$form.ShowDialog()
}

TestCacheGraphique
FenetreGraphique