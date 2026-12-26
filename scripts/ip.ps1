Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$msgTitle = "IP Tools - ToolsBox"

function Message($texte) {
    [void][System.Windows.MessageBox]::Show($texte, $msgTitle)
}

$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Message "Relancez PowerShell en tant qu'administrateur."
    return
}

$form = New-Object System.Windows.Forms.Form
$form.Text = $msgTitle
$form.ClientSize = New-Object System.Drawing.Size(420, 380)
$form.MinimumSize = New-Object System.Drawing.Size(380, 400)
$form.StartPosition = "CenterScreen"

$grille = New-Object System.Windows.Forms.TableLayoutPanel
$grille.Dock = "Fill"
$grille.ColumnCount = 2
$grille.Padding = New-Object System.Windows.Forms.Padding(15)
$grille.AutoScroll = $true
[void]$grille.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle("Percent", 40)))
[void]$grille.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle("Percent", 60)))
$form.Controls.Add($grille)

function AjouterLigne($texte, $controle) {
    $label = New-Object System.Windows.Forms.Label
    $label.Text = $texte
    $label.AutoSize = $true
    $label.Anchor = "Left"
    $controle.Anchor = "Left,Right"
    $controle.Margin = New-Object System.Windows.Forms.Padding(3, 7, 3, 7)
    $grille.Controls.Add($label)
    $grille.Controls.Add($controle)
}

$carte = New-Object System.Windows.Forms.ComboBox
$carte.DropDownStyle = "DropDownList"
Get-NetAdapter -Physical | ForEach-Object { [void]$carte.Items.Add($_.Name) }
if ($carte.Items.Count -gt 0) { $carte.SelectedIndex = 0 }

$mode = New-Object System.Windows.Forms.ComboBox
$mode.DropDownStyle = "DropDownList"
$mode.Items.AddRange(@("Automatique (DHCP)", "Adresse fixe"))

$ip = New-Object System.Windows.Forms.TextBox
$prefixe = New-Object System.Windows.Forms.NumericUpDown
$prefixe.Minimum = 1
$prefixe.Maximum = 32
$prefixe.Value = 24
$passerelle = New-Object System.Windows.Forms.TextBox
$dns1 = New-Object System.Windows.Forms.TextBox
$dns2 = New-Object System.Windows.Forms.TextBox

AjouterLigne "Carte reseau" $carte
AjouterLigne "Mode" $mode
AjouterLigne "Adresse IP" $ip
AjouterLigne "Masque (prefixe /)" $prefixe
AjouterLigne "Passerelle" $passerelle
AjouterLigne "DNS principal" $dns1
AjouterLigne "DNS secondaire" $dns2

$mode.Add_SelectedIndexChanged({
    $fixe = $mode.SelectedIndex -eq 1
    foreach ($c in $ip, $prefixe, $passerelle, $dns1, $dns2) { $c.Enabled = $fixe }
})
$mode.SelectedIndex = 1
$mode.SelectedIndex = 0

function IPValide($adresse) {
    return $adresse -match '^((25[0-5]|2[0-4]\d|1?\d?\d)\.){3}(25[0-5]|2[0-4]\d|1?\d?\d)$'
}

$appliquer = New-Object System.Windows.Forms.Button
$appliquer.Text = "Appliquer"
$appliquer.Height = 32
$appliquer.Add_Click({
    $nom = $carte.SelectedItem
    if (-not $nom) { Message "Choisissez une carte reseau."; return }

    $fixe = $mode.SelectedIndex -eq 1
    if ($fixe) {
        if (-not (IPValide $ip.Text)) { Message "Adresse IP invalide."; return }
        foreach ($champ in $passerelle.Text, $dns1.Text, $dns2.Text) {
            if ($champ -and -not (IPValide $champ)) { Message "Adresse invalide : $champ"; return }
        }
    }

    try {
        # Supprime l'ancienne passerelle
        Remove-NetRoute -InterfaceAlias $nom -DestinationPrefix "0.0.0.0/0" -Confirm:$false -ErrorAction SilentlyContinue

        if ($fixe) {
            Set-NetIPInterface -InterfaceAlias $nom -AddressFamily IPv4 -Dhcp Disabled -ErrorAction Stop
            Remove-NetIPAddress -InterfaceAlias $nom -AddressFamily IPv4 -Confirm:$false -ErrorAction SilentlyContinue

            $params = @{ InterfaceAlias = $nom; IPAddress = $ip.Text; PrefixLength = [int]$prefixe.Value }
            if ($passerelle.Text) { $params.DefaultGateway = $passerelle.Text }
            New-NetIPAddress @params -ErrorAction Stop | Out-Null

            $serveurs = @($dns1.Text, $dns2.Text) | Where-Object { $_ }
            if ($serveurs) {
                Set-DnsClientServerAddress -InterfaceAlias $nom -ServerAddresses $serveurs -ErrorAction Stop
            }
        } else {
            Set-NetIPInterface -InterfaceAlias $nom -AddressFamily IPv4 -Dhcp Enabled -ErrorAction Stop
            Set-DnsClientServerAddress -InterfaceAlias $nom -ResetServerAddresses -ErrorAction Stop
            ipconfig /renew "$nom" | Out-Null
        }
        Message "Configuration appliquee sur $nom."
    } catch {
        Message "Erreur : $($_.Exception.Message)"
    }
})
AjouterLigne "" $appliquer

[void]$form.ShowDialog()