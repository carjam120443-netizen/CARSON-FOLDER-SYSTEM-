# Carson Folder System
# A small, safe PowerShell 5.1+ utility for .folder manifest files.
[CmdletBinding()]
param(
    [ValidateSet("Help", "Init", "Info", "Validate", "Read")]
    [string]$Command = "Help",

    [string]$Path = ".\\demo.folder",

    [string]$Name = "New Carson Folder",

    [string]$Description = "A logical folder manifest managed by Carson Folder System."
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Get-FolderManifest {
    param([Parameter(Mandatory = $true)][string]$FilePath)

    if (-not (Test-Path -LiteralPath $FilePath -PathType Leaf)) {
        throw "File not found: $FilePath"
    }

    $raw = Get-Content -LiteralPath $FilePath -Raw
    if ([string]::IsNullOrWhiteSpace($raw)) {
        throw "The .folder file is empty."
    }

    try {
        return ($raw | ConvertFrom-Json -ErrorAction Stop)
    }
    catch {
        throw "Invalid .folder JSON: $($_.Exception.Message)"
    }
}

function Show-Help {
    Write-Host "CARSON FOLDER SYSTEM" -ForegroundColor Cyan
    Write-Host "Usage: .\\CarsonFolderSystem.ps1 -Command <Help|Init|Info|Validate|Read> -Path <file.folder>"
    Write-Host ""
    Write-Host "Commands:"
    Write-Host "  Init      Create a new .folder manifest"
    Write-Host "  Info      Show manifest details"
    Write-Host "  Validate  Check that the manifest has the required fields"
    Write-Host "  Read      Print the manifest as JSON"
    Write-Host ""
    Write-Host "Example:"
    Write-Host '  .\\CarsonFolderSystem.ps1 -Command Init -Path .\\demo.folder'
}

try {
    switch ($Command) {
        "Help" {
            Show-Help
        }
        "Init" {
            if (Test-Path -LiteralPath $Path) {
                throw "Refusing to overwrite an existing path: $Path"
            }

            $manifest = [ordered]@{
                format = "CarsonFolder"
                version = "1.0"
                name = $Name
                description = $Description
                created = (Get-Date).ToString("o")
                creator = "Carson"
                status = "Operational"
            }

            $parent = Split-Path -Parent $Path
            if ($parent -and -not (Test-Path -LiteralPath $parent)) {
                New-Item -ItemType Directory -Path $parent -Force | Out-Null
            }

            $manifest | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $Path -Encoding UTF8
            Write-Host "Created .folder manifest: $Path" -ForegroundColor Green
        }
        "Info" {
            $data = Get-FolderManifest -FilePath $Path
            Write-Host "=== CARSON FOLDER SYSTEM ===" -ForegroundColor Cyan
            Write-Host ("Name:        {0}" -f $data.name)
            Write-Host ("Format:      {0}" -f $data.format)
            Write-Host ("Version:     {0}" -f $data.version)
            Write-Host ("Description: {0}" -f $data.description)
            Write-Host ("Creator:     {0}" -f $data.creator)
            Write-Host ("Status:      {0}" -f $data.status)
            Write-Host ("File:        {0}" -f (Resolve-Path -LiteralPath $Path).Path)
            Write-Host ("Size:        {0} bytes" -f (Get-Item -LiteralPath $Path).Length)
        }
        "Validate" {
            $data = Get-FolderManifest -FilePath $Path
            $required = @("format", "version", "name", "description", "created", "creator", "status")
            $missing = @($required | Where-Object {
                $null -eq $data.PSObject.Properties[$_]
            })

            if ($missing.Count -gt 0) {
                throw ("Missing required field(s): " + ($missing -join ", "))
            }
            if ($data.format -ne "CarsonFolder") {
                throw "Unsupported format identifier: $($data.format)"
            }

            Write-Host "Manifest is valid." -ForegroundColor Green
            Write-Host "Format: $($data.format) v$($data.version)"
        }
        "Read" {
            $data = Get-FolderManifest -FilePath $Path
            $data | ConvertTo-Json -Depth 10
        }
    }
}
catch {
    Write-Error $_
    exit 1
}
