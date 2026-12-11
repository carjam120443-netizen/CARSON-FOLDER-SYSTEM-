# Carson Folder System

A tiny experimental file format and PowerShell utility for **`.folder` manifest files**.

A `.folder` file is a regular text file containing JSON metadata. It is not a real Windows directory, and Windows does not execute it as a script. The included PowerShell tool reads and manages the manifest safely.

## Features

- Create a new `.folder` manifest.
- Display its name, format, version, description, creator, location, and size.
- Validate required fields and the format identifier.
- Print the manifest as formatted JSON.
- Works with Windows PowerShell 5.1 and PowerShell 7.
- Refuses to overwrite an existing file during initialization.

## Quick start

Open PowerShell in the repository folder:

```powershell
# Create a manifest
.\src\CarsonFolderSystem.ps1 -Command Init -Path .\demo.folder -Name "My First Carson Folder"

# Show its information
.\src\CarsonFolderSystem.ps1 -Command Info -Path .\demo.folder

# Validate it
.\src\CarsonFolderSystem.ps1 -Command Validate -Path .\demo.folder

# Read the JSON
.\src\CarsonFolderSystem.ps1 -Command Read -Path .\demo.folder

# Show help
.\src\CarsonFolderSystem.ps1 -Command Help
```

If your PowerShell execution policy blocks local scripts, you can invoke the script for the current process without changing the machine-wide policy:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\src\CarsonFolderSystem.ps1 -Command Info -Path .\demo.folder
```

## Manifest format

Example `.folder` file:

```json
{
  "format": "CarsonFolder",
  "version": "1.0",
  "name": "Demo Folder",
  "description": "An example Carson Folder System manifest.",
  "created": "2026-12-10T19:00:00.0000000-05:00",
  "creator": "Carson",
  "status": "Operational"
}
```

The example manifest lives at [examples/demo.folder](examples/demo.folder).

## Commands

| Command | Purpose |
| --- | --- |
| `Help` | Show usage and command list |
| `Init` | Create a manifest; never overwrites an existing path |
| `Info` | Display manifest metadata |
| `Validate` | Check required fields and format |
| `Read` | Print the manifest as JSON |

## Project layout

```text
CARSON-FOLDER-SYSTEM-/
├── examples/
│   └── demo.folder
├── src/
│   └── CarsonFolderSystem.ps1
└── README.md
```

## Notes

- The `.folder` extension is experimental and is not a registered Windows file format.
- The PowerShell utility must be run explicitly; Windows will not automatically recognize `.folder` files.
- Manifest files are data only. The tool does not execute content from them.

Made for the Carson file-extension experiments.
