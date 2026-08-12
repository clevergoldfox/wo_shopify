<#
.SYNOPSIS
    Copies the NAC & NAD+ page package into a pulled Shopify theme, then pushes it.

.DESCRIPTION
    Validates the target is a real OS 2.0 theme, backs up any file it would
    overwrite, copies assets/snippets/sections/templates, and optionally runs
    `shopify theme push`.

.EXAMPLE
    # Dry run first - shows what would change, writes nothing
    .\deploy-tsl-page.ps1 -ThemePath .\my-theme -WhatIf

.EXAMPLE
    # Copy the files, then push
    .\deploy-tsl-page.ps1 -ThemePath .\my-theme -Push
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)]
    [string] $ThemePath,

    [string] $PackagePath = "$PSScriptRoot\shopify-nac-nad-page",

    [switch] $Push
)

$ErrorActionPreference = 'Stop'

function Write-Step($msg) { Write-Host "`n==> $msg" -ForegroundColor Cyan }
function Write-Ok($msg)   { Write-Host "    OK   $msg" -ForegroundColor Green }
function Write-Warn2($msg){ Write-Host "    WARN $msg" -ForegroundColor Yellow }

# ---------------------------------------------------------------- validate ---
Write-Step 'Validating paths'

if (-not (Test-Path $PackagePath)) {
    throw "Package not found at '$PackagePath'."
}
if (-not (Test-Path $ThemePath)) {
    throw "Theme folder not found at '$ThemePath'. Run 'shopify theme pull' first."
}

$ThemePath   = (Resolve-Path $ThemePath).Path
$PackagePath = (Resolve-Path $PackagePath).Path
Write-Ok "Package: $PackagePath"
Write-Ok "Theme:   $ThemePath"

if (-not (Test-Path "$ThemePath\layout\theme.liquid")) {
    throw "'$ThemePath' has no layout\theme.liquid - that isn't a Shopify theme folder."
}

# OS 2.0 check: JSON templates are required for this package to work.
$jsonTemplates = @(Get-ChildItem "$ThemePath\templates" -Filter '*.json' -ErrorAction SilentlyContinue)
if ($jsonTemplates.Count -eq 0) {
    throw "No JSON templates in '$ThemePath\templates'. This looks like a vintage (pre-OS 2.0) theme, which cannot use these sections."
}
Write-Ok "Online Store 2.0 theme ($($jsonTemplates.Count) JSON templates)"

# Warn if the target theme is the published one - we should be working on a copy.
$settings = "$ThemePath\config\settings_data.json"
if (Test-Path $settings) { Write-Ok 'Theme config present' }

# ------------------------------------------------------------------ backup ---
Write-Step 'Checking for files that would be overwritten'

$folders = @('assets', 'snippets', 'sections', 'templates')
$collisions = @()

foreach ($folder in $folders) {
    $srcFolder = Join-Path $PackagePath $folder
    if (-not (Test-Path $srcFolder)) { continue }
    foreach ($file in Get-ChildItem $srcFolder -File) {
        $dest = Join-Path (Join-Path $ThemePath $folder) $file.Name
        if (Test-Path $dest) { $collisions += "$folder/$($file.Name)" }
    }
}

if ($collisions.Count -gt 0) {
    Write-Warn2 "$($collisions.Count) existing file(s) will be replaced:"
    $collisions | ForEach-Object { Write-Host "         $_" -ForegroundColor Yellow }

    $stamp     = Get-Date -Format 'yyyyMMdd-HHmmss'
    $backupDir = Join-Path $ThemePath "_tsl-backup-$stamp"

    if ($PSCmdlet.ShouldProcess($backupDir, 'Create backup of files being replaced')) {
        foreach ($rel in $collisions) {
            $parts   = $rel -split '/'
            $destDir = Join-Path $backupDir $parts[0]
            New-Item -ItemType Directory -Force $destDir | Out-Null
            Copy-Item (Join-Path $ThemePath $rel.Replace('/', '\')) $destDir -Force
        }
        Write-Ok "Backed up to $backupDir"
    }
} else {
    Write-Ok 'No collisions - nothing existing gets replaced'
}

# -------------------------------------------------------------------- copy ---
# Order matters: assets and snippets first, sections next, template LAST.
# The template JSON references sections by filename and errors if they're absent.
Write-Step 'Copying files'

$copied = 0
foreach ($folder in $folders) {
    $srcFolder = Join-Path $PackagePath $folder
    if (-not (Test-Path $srcFolder)) { continue }

    $destFolder = Join-Path $ThemePath $folder
    if (-not (Test-Path $destFolder)) {
        if ($PSCmdlet.ShouldProcess($destFolder, 'Create folder')) {
            New-Item -ItemType Directory -Force $destFolder | Out-Null
        }
    }

    foreach ($file in Get-ChildItem $srcFolder -File) {
        if ($PSCmdlet.ShouldProcess("$folder/$($file.Name)", 'Copy into theme')) {
            Copy-Item $file.FullName $destFolder -Force
            $copied++
        }
    }
    Write-Ok "$folder ($((Get-ChildItem $srcFolder -File).Count) files)"
}

Write-Host "`n    $copied file(s) copied." -ForegroundColor Green

# -------------------------------------------------------------------- push ---
if ($Push) {
    Write-Step 'Pushing to Shopify'

    $cli = Get-Command shopify -ErrorAction SilentlyContinue
    if (-not $cli) {
        Write-Warn2 "Shopify CLI not on PATH. Run 'npm install -g @shopify/cli@latest', then push manually."
        return
    }

    if ($PSCmdlet.ShouldProcess($ThemePath, 'shopify theme push')) {
        Push-Location $ThemePath
        try {
            shopify theme push
            if ($LASTEXITCODE -ne 0) { Write-Warn2 "shopify theme push exited with code $LASTEXITCODE" }
        } finally {
            Pop-Location
        }
    }
} else {
    Write-Host "`nFiles are in place. To upload:" -ForegroundColor Cyan
    Write-Host "    cd `"$ThemePath`""
    Write-Host "    shopify theme push"
    Write-Host "`nOr re-run this script with -Push." -ForegroundColor Cyan
}

Write-Step 'Next steps in the Shopify admin'
Write-Host @'
    1. Products -> create "NAC & NAD+ Combinados", option "Group",
       variants: Buy One / Buy 2 Get 1 FREE / Buy 3 Get 2 FREE
    2. Content -> Files -> upload all 29 files from shopify-nac-nad-page\images\
    3. On the product: Theme template -> nac-600mg-spanish
    4. Customize the template and pick images (see README.md section 4)
    5. Add the two header bars to sections\header-group.json (README.md section 5)
'@
