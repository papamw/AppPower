#Requires -Version 5.1
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# ─── Chargement des panels ────────────────────────────────────────────────────
. "$PSScriptRoot\panels\Systeme.ps1"
. "$PSScriptRoot\panels\Reseau.ps1"
. "$PSScriptRoot\panels\Fichier.ps1"
. "$PSScriptRoot\panels\Imprimantes.ps1"

# ─── Main Form ───────────────────────────────────────────────────────────────
$form = New-Object System.Windows.Forms.Form
$form.Text          = "AppPower"
$form.Size          = New-Object System.Drawing.Size(800, 600)
$form.StartPosition = "CenterScreen"

# ─── Zone de contenu ─────────────────────────────────────────────────────────
$contentPanel = New-Object System.Windows.Forms.Panel
$contentPanel.Dock = "Fill"
[void]$form.Controls.Add($contentPanel)

function Show-Panel($newPanel) {
    $contentPanel.Controls.Clear()
    [void]$contentPanel.Controls.Add($newPanel)
}

# ─── Menu ─────────────────────────────────────────────────────────────────────
$menuStrip = New-Object System.Windows.Forms.MenuStrip

$menuSystem     = New-Object System.Windows.Forms.ToolStripMenuItem "Gestion Système"
$menuReseau     = New-Object System.Windows.Forms.ToolStripMenuItem "Gestion Réseau"
$menuFichier    = New-Object System.Windows.Forms.ToolStripMenuItem "Gestion Fichier"
$menuImprimante = New-Object System.Windows.Forms.ToolStripMenuItem "Gestion Imprimantes"

$menuSystem.Add_Click({     Show-Panel (New-SystemePanel)     })
$menuReseau.Add_Click({     Show-Panel (New-ReseauPanel)      })
$menuFichier.Add_Click({    Show-Panel (New-FichierPanel)     })
$menuImprimante.Add_Click({ Show-Panel (New-ImprimantesPanel) })

$menuStrip.Items.AddRange(@($menuSystem, $menuReseau, $menuFichier, $menuImprimante))
$form.MainMenuStrip = $menuStrip
[void]$form.Controls.Add($menuStrip)

# ─── Panel par défaut ────────────────────────────────────────────────────────
$form.Add_Shown({ Show-Panel (New-SystemePanel) })

# ─── Entry Point ─────────────────────────────────────────────────────────────
[System.Windows.Forms.Application]::Run($form)
