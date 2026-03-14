#Requires -Version 5.1
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# ─── Main Form ───────────────────────────────────────────────────────────────
$form = New-Object System.Windows.Forms.Form
$form.Text    = "AppPower"
$form.Size    = New-Object System.Drawing.Size(800, 600)
$form.StartPosition = "CenterScreen"

# ─── Entry Point ─────────────────────────────────────────────────────────────
[System.Windows.Forms.Application]::Run($form)
