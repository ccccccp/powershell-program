param(
    [string]$Name = "ResizeInfoApp",
    [string]$Title = "Resize Info Viewer",
    [string]$OutputDir = ".",
    [switch]$Launch
)

$ErrorActionPreference = "Stop"

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$resolvedOutputDir = (Resolve-Path -LiteralPath $OutputDir).Path
$outputExe = Join-Path $resolvedOutputDir ($Name + ".exe")

if (Test-Path -LiteralPath $outputExe) {
    throw "Output file already exists: $outputExe"
}

$escapedTitle = $Title.Replace('"', '""')

$source = @"
using System;
using System.Drawing;
using System.Windows.Forms;

public sealed class ResizeInfoForm : Form
{
    private readonly Label sizeLabel;
    private readonly Label ratioLabel;
    private readonly Label hintLabel;
    private readonly Panel cardPanel;

    public ResizeInfoForm()
    {
        Text = "$escapedTitle";
        StartPosition = FormStartPosition.CenterScreen;
        MinimumSize = new Size(320, 220);
        Size = new Size(720, 480);
        BackColor = Color.FromArgb(245, 247, 250);
        Font = new Font("Segoe UI", 11F, FontStyle.Regular, GraphicsUnit.Point);

        cardPanel = new Panel();
        cardPanel.Dock = DockStyle.Fill;
        cardPanel.Padding = new Padding(24);
        cardPanel.BackColor = Color.White;

        sizeLabel = new Label();
        sizeLabel.Dock = DockStyle.Top;
        sizeLabel.Height = 72;
        sizeLabel.Font = new Font("Consolas", 22F, FontStyle.Bold, GraphicsUnit.Point);
        sizeLabel.ForeColor = Color.FromArgb(32, 45, 64);
        sizeLabel.TextAlign = ContentAlignment.MiddleLeft;

        ratioLabel = new Label();
        ratioLabel.Dock = DockStyle.Top;
        ratioLabel.Height = 52;
        ratioLabel.Font = new Font("Consolas", 18F, FontStyle.Regular, GraphicsUnit.Point);
        ratioLabel.ForeColor = Color.FromArgb(0, 120, 90);
        ratioLabel.TextAlign = ContentAlignment.MiddleLeft;

        hintLabel = new Label();
        hintLabel.Dock = DockStyle.Fill;
        hintLabel.Font = new Font("Segoe UI", 11F, FontStyle.Regular, GraphicsUnit.Point);
        hintLabel.ForeColor = Color.FromArgb(90, 98, 110);
        hintLabel.Text = "Drag any window edge or corner to resize. Values below use the full window size, including title bar and borders.";

        cardPanel.Controls.Add(hintLabel);
        cardPanel.Controls.Add(ratioLabel);
        cardPanel.Controls.Add(sizeLabel);
        Controls.Add(cardPanel);

        Resize += (_, __) => UpdateMetrics();
        Shown += (_, __) => UpdateMetrics();
    }

    private void UpdateMetrics()
    {
        int width = Size.Width;
        int height = Size.Height;
        string ratio = height == 0 ? "N/A" : ((double)width / height).ToString("0.000");

        sizeLabel.Text = string.Format("Width: {0}px   Height: {1}px", width, height);
        ratioLabel.Text = string.Format("Aspect ratio: {0}", ratio);
    }
}

public static class Program
{
    [STAThread]
    public static void Main()
    {
        Application.EnableVisualStyles();
        Application.SetCompatibleTextRenderingDefault(false);
        Application.Run(new ResizeInfoForm());
    }
}
"@

Add-Type -TypeDefinition $source `
    -ReferencedAssemblies System.Windows.Forms, System.Drawing `
    -OutputAssembly $outputExe `
    -OutputType WindowsApplication

Write-Host "Created: $outputExe"

if ($Launch) {
    Start-Process -FilePath $outputExe
}
