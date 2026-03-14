function New-SystemePanel {
    $panel = New-Object System.Windows.Forms.Panel
    $panel.Dock = "Fill"

    $label = New-Object System.Windows.Forms.Label
    $label.Text     = "Gestion Système"
    $label.Font     = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)
    $label.AutoSize = $true
    $label.Location = New-Object System.Drawing.Point(20, 20)

    [void]$panel.Controls.Add($label)
    return $panel
}
