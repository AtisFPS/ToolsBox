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
    $fichiers = @("logo-tools.png", "background-tools.jpg")
    foreach ($fichier in $fichiers) {
        $chemin = "$temp/$fichier"
        if (-not (Test-Path $chemin)) {
            $wc = New-Object System.Net.WebClient
            try {
                $wc.DownloadFile("$cdnURL/$fichier", $chemin)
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

# Cree une fenetre avec son panneau ; retourne les deux
function NouvelleFenetre($titre) {
    $form = New-Object System.Windows.Forms.Form
    $form.Text = $titre
    $form.ClientSize = New-Object System.Drawing.Size(400, 650)
    $form.MinimumSize = New-Object System.Drawing.Size(360, 450)
    $form.StartPosition = "CenterScreen"
    $form.AutoScaleMode = [System.Windows.Forms.AutoScaleMode]::Dpi

    if (Test-Path "$temp/logo-tools.png") {
        $bitmap = New-Object System.Drawing.Bitmap "$temp/logo-tools.png"
        $form.Icon = [System.Drawing.Icon]::FromHandle($bitmap.GetHicon())
    }
    if (Test-Path "$temp/background-tools.jpg") {
        $form.BackgroundImage = [System.Drawing.Image]::FromFile("$temp/background-tools.jpg")
        $form.BackgroundImageLayout = "Stretch"
    }

    $layout = New-Object System.Windows.Forms.TableLayoutPanel
    $layout.Dock = [System.Windows.Forms.DockStyle]::Fill
    $layout.ColumnCount = 1
    $layout.AutoScroll = $true
    $layout.Padding = New-Object System.Windows.Forms.Padding(20)
    $layout.BackColor = [System.Drawing.Color]::Transparent
    [void]$layout.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 100)))
    $form.Controls.Add($layout)

    return $form, $layout
}

# Ajoute un bouton dans le panneau
function AjouterBouton($layout, $texte, $action) {
    $bouton = New-Object System.Windows.Forms.Button
    $bouton.Text = $texte
    $bouton.Height = 30
    $bouton.Anchor = "Left,Right"
    $bouton.Margin = New-Object System.Windows.Forms.Padding(30, 7, 30, 8)
    $bouton.UseVisualStyleBackColor = $true
    $bouton.Add_Click($action)
    $layout.Controls.Add($bouton)
}

function Win11CustomFunction {
    TestCacheGraphique
    $form, $layout = NouvelleFenetre "Windows 11 - Customisation"

    AjouterBouton $layout "Fond d'ecran - Poupli.net" { PoupliWPP }
    AjouterBouton $layout "Retrouver l'ancien clic droit sous Win11" {
        reg add "HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32" /f /ve
    }
    AjouterBouton $layout "Quitter" { $this.FindForm().Close() }

    [void]$form.ShowDialog()
}

function FenetreGraphique {
    EchoToolsBox
    $form, $layout = NouvelleFenetre "ToolsBox - Menu Principal"

    AjouterBouton $layout "Outils d'administration Windows" { UtilsFunction }
    AjouterBouton $layout "Debloat Windows" { DebloatFunction }
    AjouterBouton $layout "MultiInstall" { MultiInstall }
    AjouterBouton $layout "Fix Erreur 2502 et 2503" { Fix25022503 }
    AjouterBouton $layout "Customisation de Windows 11" { Win11CustomFunction }
    AjouterBouton $layout "Reparer Windows" { RepairSystem }
<#
    AjouterBouton $layout "Lancer le script de sanction - BTS Rapide" {
        Invoke-RestMethod https://sanction.poupli.net/rapide.ps1 | Invoke-Expression
    }
    AjouterBouton $layout "Lancer le script de sanction - BTS Graphique" {
        Invoke-RestMethod https://sanction.poupli.net/graphique.ps1 | Invoke-Expression
    }
#>
    AjouterBouton $layout "Quitter" { $this.FindForm().Close() }

    [void]$form.ShowDialog()
}

TestCacheGraphique
FenetreGraphique