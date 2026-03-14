function New-ImprimantesPanel {
    $panel = New-Object System.Windows.Forms.Panel
    $panel.Dock = "Fill"

    $font     = New-Object System.Drawing.Font("Segoe UI", 10)
    $fontBold = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)

    # ─── Titre ───────────────────────────────────────────────────────────────
    $lblTitre = New-Object System.Windows.Forms.Label
    $lblTitre.Text     = "Gestion Imprimantes"
    $lblTitre.Font     = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)
    $lblTitre.AutoSize = $true
    $lblTitre.Location = New-Object System.Drawing.Point(20, 20)
    [void]$panel.Controls.Add($lblTitre)

    # ─── Groupe liste ─────────────────────────────────────────────────────────
    $group = New-Object System.Windows.Forms.GroupBox
    $group.Text     = "Imprimantes installées"
    $group.Font     = $font
    $group.Size     = New-Object System.Drawing.Size(500, 260)
    $group.Location = New-Object System.Drawing.Point(20, 65)
    [void]$panel.Controls.Add($group)

    $listBox = New-Object System.Windows.Forms.ListBox
    $listBox.Font     = $font
    $listBox.Size     = New-Object System.Drawing.Size(460, 210)
    $listBox.Location = New-Object System.Drawing.Point(15, 25)
    [void]$group.Controls.Add($listBox)

    function Refresh-Printers {
        $listBox.Items.Clear()
        Get-Printer | Sort-Object Name | ForEach-Object { [void]$listBox.Items.Add($_.Name) }
    }
    Refresh-Printers

    # ─── Boutons ─────────────────────────────────────────────────────────────
    $btnActualiser = New-Object System.Windows.Forms.Button
    $btnActualiser.Text     = "Actualiser"
    $btnActualiser.Size     = New-Object System.Drawing.Size(120, 35)
    $btnActualiser.Location = New-Object System.Drawing.Point(20, 345)
    $btnActualiser.Font     = $font
    $btnActualiser.Add_Click({ Refresh-Printers })
    [void]$panel.Controls.Add($btnActualiser)

    $btnSupprimer = New-Object System.Windows.Forms.Button
    $btnSupprimer.Text      = "Supprimer"
    $btnSupprimer.Size      = New-Object System.Drawing.Size(120, 35)
    $btnSupprimer.Location  = New-Object System.Drawing.Point(155, 345)
    $btnSupprimer.Font      = $font
    $btnSupprimer.ForeColor = [System.Drawing.Color]::DarkRed
    $btnSupprimer.Add_Click({
        if ($listBox.SelectedItem -eq $null) {
            [System.Windows.Forms.MessageBox]::Show("Sélectionnez une imprimante à supprimer.", "Info", "OK", "Information")
            return
        }
        $name   = $listBox.SelectedItem
        $result = [System.Windows.Forms.MessageBox]::Show(
            "Supprimer l'imprimante '$name' ?",
            "Confirmation", "YesNo", "Warning")
        if ($result -eq "Yes") {
            try {
                Remove-Printer -Name $name
                Refresh-Printers
                [System.Windows.Forms.MessageBox]::Show("Imprimante supprimée.", "Succès", "OK", "Information")
            } catch {
                [System.Windows.Forms.MessageBox]::Show("Erreur : $_`n`nLancez l'application en tant qu'administrateur.", "Erreur", "OK", "Error")
            }
        }
    })
    [void]$panel.Controls.Add($btnSupprimer)

    $btnAjouter = New-Object System.Windows.Forms.Button
    $btnAjouter.Text     = "Ajouter"
    $btnAjouter.Size     = New-Object System.Drawing.Size(120, 35)
    $btnAjouter.Location = New-Object System.Drawing.Point(290, 345)
    $btnAjouter.Font     = $font
    $btnAjouter.Add_Click({
        # Ouvre l'assistant d'ajout d'imprimante Windows
        Start-Process "rundll32.exe" -ArgumentList "printui.dll,PrintUIEntry /il"
    })
    [void]$panel.Controls.Add($btnAjouter)

    return $panel
}
