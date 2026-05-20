$ErrorActionPreference = 'SilentlyContinue'

$timestamp  = Get-Date -Format 'yyyy-MM-dd_HHmmss'
$desktop    = [Environment]::GetFolderPath('Desktop')
$targetRoot = Join-Path $desktop "Backup_Files_$timestamp"

$searchPaths = @(
    @{ Label = 'Desktop';   Path = [Environment]::GetFolderPath('Desktop') },
    @{ Label = 'Documents'; Path = [Environment]::GetFolderPath('MyDocuments') },
    @{ Label = 'Downloads'; Path = Join-Path $env:USERPROFILE 'Downloads' },
    @{ Label = 'Pictures';  Path = Join-Path $env:USERPROFILE 'Pictures' }
)

Write-Host 'Starting...'
Write-Host "Target folder: $targetRoot"
New-Item -ItemType Directory -Path $targetRoot -Force | Out-Null

$itemCount   = 0
$fileCount   = 0
$folderCount = 0
$skipCount   = 0

foreach ($entry in $searchPaths) {
    $label = $entry.Label
    $path  = $entry.Path

    if (-not (Test-Path $path)) {
        Write-Host "Path not found: $path"
        continue
    }

    $destinationBase = Join-Path $targetRoot $label
    New-Item -ItemType Directory -Path $destinationBase -Force | Out-Null

    Write-Host ''
    Write-Host "Scanning: $label -> $path"

    Get-ChildItem -Path $path -Force | ForEach-Object {
        $item = $_

        try {
            # Не копируем текущую резервную папку и старые резервные папки с рабочего стола
            if ($item.FullName.StartsWith($targetRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
                $script:skipCount++
                return
            }

            if ($label -eq 'Desktop' -and $item.PSIsContainer -and $item.Name -like 'Backup_Files_*') {
                $script:skipCount++
                return
            }

            $destination = Join-Path $destinationBase $item.Name

            if ($item.PSIsContainer) {
                Copy-Item -Path $item.FullName -Destination $destination -Recurse -Force -ErrorAction Stop
                $script:folderCount++
                $script:itemCount++
                Write-Host "Folder copied: $($item.FullName)"
            }
            else {
                Copy-Item -Path $item.FullName -Destination $destination -Force -ErrorAction Stop
                $script:fileCount++
                $script:itemCount++
                Write-Host "File copied:   $($item.FullName)"
            }
        }
        catch {
            $script:skipCount++
            Write-Host "Skipped:      $($item.FullName)"
        }
    }
}

Write-Host ''
Write-Host 'Done.'
Write-Host "Total items copied: $itemCount"
Write-Host "Files copied:       $fileCount"
Write-Host "Folders copied:     $folderCount"
Write-Host "Skipped:            $skipCount"
Write-Host "Saved to:           $targetRoot"
Pause
