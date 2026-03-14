function New-ReseauPanel {
    $panel = New-Object System.Windows.Forms.Panel
    $panel.Dock = "Fill"

    $font     = New-Object System.Drawing.Font("Segoe UI", 10)
    $fontBold = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)

    # ─── Titre ───────────────────────────────────────────────────────────────
    $lblTitre = New-Object System.Windows.Forms.Label
    $lblTitre.Text     = "Gestion Réseau"
    $lblTitre.Font     = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)
    $lblTitre.AutoSize = $true
    $lblTitre.Location = New-Object System.Drawing.Point(20, 20)
    $panel.Controls.Add($lblTitre)

    # ─── Groupe infos réseau ─────────────────────────────────────────────────
    $group = New-Object System.Windows.Forms.GroupBox
    $group.Text     = "Informations réseau (temps réel)"
    $group.Font     = $font
    $group.Size     = New-Object System.Drawing.Size(520, 185)
    $group.Location = New-Object System.Drawing.Point(20, 65)
    $panel.Controls.Add($group)

    # Étiquettes fixes
    $staticLabels = @("Adaptateur :", "Adresse IP :", "Passerelle :", "DNS :", "État :")
    $valControls  = @{}
    $y = 22

    foreach ($lbl in $staticLabels) {
        $l = New-Object System.Windows.Forms.Label
        $l.Text     = $lbl
        $l.Font     = $fontBold
        $l.AutoSize = $true
        $l.Location = New-Object System.Drawing.Point(15, $y)
        $group.Controls.Add($l)

        $v = New-Object System.Windows.Forms.Label
        $v.Font     = $font
        $v.AutoSize = $true
        $v.Location = New-Object System.Drawing.Point(140, $y)
        $group.Controls.Add($v)
        $valControls[$lbl] = $v
        $y += 30
    }

    # ─── Fonction de mise à jour ─────────────────────────────────────────────
    function Update-NetworkInfo {
        $netCfg  = Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway -ne $null } | Select-Object -First 1
        $adapter = if ($netCfg) { Get-NetAdapter -InterfaceIndex $netCfg.InterfaceIndex -ErrorAction SilentlyContinue } else { $null }

        $valControls["Adaptateur :"].Text = if ($adapter) { $adapter.Name }                                                                          else { "N/A" }
        $valControls["Adresse IP :"].Text = if ($netCfg)  { $netCfg.IPv4Address.IPAddress -join ", " }                                              else { "N/A" }
        $valControls["Passerelle :"].Text = if ($netCfg)  { $netCfg.IPv4DefaultGateway.NextHop }                                                    else { "N/A" }
        $dns = if ($netCfg) { ($netCfg.DNSServer | Where-Object { $_.AddressFamily -eq 2 } | Select-Object -ExpandProperty ServerAddresses) -join ", " } else { "" }
        $valControls["DNS :"].Text        = if ($dns)     { $dns }                                                                                   else { "N/A" }

        if ($adapter) {
            $valControls["État :"].Text      = $adapter.Status
            $valControls["État :"].ForeColor = if ($adapter.Status -eq "Up") { [System.Drawing.Color]::Green } else { [System.Drawing.Color]::DarkRed }
        } else {
            $valControls["État :"].Text      = "Déconnecté"
            $valControls["État :"].ForeColor = [System.Drawing.Color]::DarkRed
        }
    }

    Update-NetworkInfo

    # ─── Timer temps réel ────────────────────────────────────────────────────
    $timer = New-Object System.Windows.Forms.Timer
    $timer.Interval = 2000
    $timer.Add_Tick({ Update-NetworkInfo })
    $timer.Start()
    $panel.Add_Disposed({ $timer.Stop(); $timer.Dispose() })

    # ─── Boutons ─────────────────────────────────────────────────────────────
    $btnRenouveler = New-Object System.Windows.Forms.Button
    $btnRenouveler.Text     = "Renouveler l'adresse IP"
    $btnRenouveler.Size     = New-Object System.Drawing.Size(200, 35)
    $btnRenouveler.Location = New-Object System.Drawing.Point(20, 270)
    $btnRenouveler.Font     = $font
    $btnRenouveler.Add_Click({
        $btnRenouveler.Enabled = $false
        $btnRenouveler.Text    = "Renouvellement..."
        try {
            Start-Process "ipconfig" -ArgumentList "/release" -WindowStyle Hidden -Wait
            Start-Process "ipconfig" -ArgumentList "/renew"   -WindowStyle Hidden -Wait
            Update-NetworkInfo
            [System.Windows.Forms.MessageBox]::Show("Adresse IP renouvelée avec succès.", "Succès", "OK", "Information")
        } catch {
            [System.Windows.Forms.MessageBox]::Show("Erreur : $_", "Erreur", "OK", "Error")
        } finally {
            $btnRenouveler.Enabled = $true
            $btnRenouveler.Text    = "Renouveler l'adresse IP"
        }
    })
    $panel.Controls.Add($btnRenouveler)

    $btnDeconnecter = New-Object System.Windows.Forms.Button
    $btnDeconnecter.Text      = "Déconnecter le réseau"
    $btnDeconnecter.Size      = New-Object System.Drawing.Size(200, 35)
    $btnDeconnecter.Location  = New-Object System.Drawing.Point(235, 270)
    $btnDeconnecter.Font      = $font
    $btnDeconnecter.ForeColor = [System.Drawing.Color]::DarkRed
    $btnDeconnecter.Add_Click({
        $result = [System.Windows.Forms.MessageBox]::Show(
            "Déconnecter la machine du réseau ?",
            "Confirmation", "YesNo", "Warning")
        if ($result -eq "Yes") {
            try {
                $adapter = Get-NetAdapter | Where-Object { $_.Status -eq "Up" } | Select-Object -First 1
                if ($adapter) {
                    Disable-NetAdapter -Name $adapter.Name -Confirm:$false
                    Update-NetworkInfo
                } else {
                    [System.Windows.Forms.MessageBox]::Show("Aucun adaptateur actif trouvé.", "Info", "OK", "Information")
                }
            } catch {
                [System.Windows.Forms.MessageBox]::Show("Erreur : $_`n`nLancez l'application en tant qu'administrateur.", "Erreur", "OK", "Error")
            }
        }
    })
    $panel.Controls.Add($btnDeconnecter)

    return $panel
}
