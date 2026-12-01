#Requires -Version 5.1
<#
  cleaner — report reclaimable space per drive, optionally clean after confirmation.
  Default = read-only scan. Nothing is deleted unless -Clean and -Categories are both given.
#>
[CmdletBinding()]
param(
  [string[]]$Drives = @(),
  [switch]$Clean,
  [string[]]$Categories = @(),
  [switch]$Recycle,
  [switch]$TopLarge,
  [int]$MinLargeMB = 500,
  [string]$StaleProjects = '',
  [int]$StaleDays = 30
)

$ErrorActionPreference = 'Stop'

function Get-Size([string]$Path) {
  if ([string]::IsNullOrWhiteSpace($Path) -or -not (Test-Path -LiteralPath $Path)) { return [long]0 }
  $m = Get-ChildItem -LiteralPath $Path -Recurse -Force -File -ErrorAction SilentlyContinue |
       Measure-Object -Property Length -Sum
  if ($m.Sum) { return [long]$m.Sum } else { return [long]0 }
}

function Format-Size([long]$Bytes) {
  if ($Bytes -ge 1GB) { return ('{0:N1} GB' -f ($Bytes / 1GB)) }
  if ($Bytes -ge 1MB) { return ('{0:N0} MB' -f ($Bytes / 1MB)) }
  return ('{0:N0} KB' -f ($Bytes / 1KB))
}

if (-not $Drives -or $Drives.Count -eq 0) {
  $Drives = Get-PSDrive -PSProvider FileSystem |
            Where-Object { $_.Used -ne $null -and $_.Free -ne $null } |
            ForEach-Object { $_.Root }
} else {
  # -File binding hands "C:\,D:\" over as one string; accept it
  $Drives = $Drives | ForEach-Object { $_ -split ',' } | Where-Object { $_.Trim() } | ForEach-Object { $_.Trim() }
}

$targets = @(
  @{ Name = 'User temp';              Path = $env:TEMP;                                                             Clean = $true;  Admin = $false }
  @{ Name = 'Windows temp';           Path = "$env:WINDIR\Temp";                                                    Clean = $true;  Admin = $true }
  @{ Name = 'Windows Update cache';   Path = "$env:WINDIR\SoftwareDistribution\Download";                           Clean = $true;  Admin = $true }
  @{ Name = 'Delivery Optimization';  Path = "$env:WINDIR\ServiceProfiles\NetworkService\AppData\Local\Microsoft\Windows\DeliveryOptimization"; Clean = $true; Admin = $true }
  @{ Name = 'Error reports';          Path = "$env:ProgramData\Microsoft\Windows\WER";                              Clean = $true;  Admin = $true }
  @{ Name = 'Crash dumps';            Path = "$env:LOCALAPPDATA\CrashDumps";                                        Clean = $true;  Admin = $false }
  @{ Name = 'npm cache';              Path = "$env:LOCALAPPDATA\npm-cache";                                         Clean = $true;  Admin = $false }
  @{ Name = 'pnpm store';             Path = "$env:LOCALAPPDATA\pnpm\store";                                        Clean = $true;  Admin = $false }
  @{ Name = 'yarn cache';             Path = "$env:LOCALAPPDATA\Yarn\Cache";                                        Clean = $true;  Admin = $false }
  @{ Name = 'pip cache';              Path = "$env:LOCALAPPDATA\pip\Cache";                                         Clean = $true;  Admin = $false }
  @{ Name = 'uv cache';               Path = $(if ($env:UV_CACHE_DIR) { $env:UV_CACHE_DIR } else { "$env:LOCALAPPDATA\uv\cache" }); Clean = $true; Admin = $false }
  @{ Name = 'NuGet packages';         Path = "$env:USERPROFILE\.nuget\packages";                                    Clean = $true;  Admin = $false }
  @{ Name = 'Gradle cache';           Path = "$env:USERPROFILE\.gradle\caches";                                     Clean = $true;  Admin = $false }
  @{ Name = 'Maven repo';             Path = "$env:USERPROFILE\.m2\repository";                                     Clean = $true;  Admin = $false }
  @{ Name = 'Cargo cache';            Path = "$env:USERPROFILE\.cargo\registry\cache";                              Clean = $true;  Admin = $false }
  @{ Name = 'Go module cache';        Path = "$env:USERPROFILE\go\pkg\mod\cache";                                   Clean = $true;  Admin = $false }
  @{ Name = 'Playwright browsers';    Path = "$env:LOCALAPPDATA\ms-playwright";                                     Clean = $true;  Admin = $false }
  @{ Name = 'Puppeteer cache';        Path = "$env:USERPROFILE\.cache\puppeteer";                                   Clean = $true;  Admin = $false }
  @{ Name = 'HuggingFace cache';      Path = "$env:USERPROFILE\.cache\huggingface";                                 Clean = $true;  Admin = $false }
  @{ Name = 'Ollama models';          Path = "$env:USERPROFILE\.ollama\models";                                     Clean = $false; Admin = $false }
  @{ Name = 'Docker Desktop data';    Path = "$env:LOCALAPPDATA\Docker\wsl";                                        Clean = $false; Admin = $false }
  @{ Name = 'Windows.old';            Path = "$env:SystemDrive\Windows.old";                                        Clean = $false; Admin = $true }
  @{ Name = 'Hibernation file';       Path = "$env:SystemDrive\hiberfil.sys";                                       Clean = $false; Admin = $false }
)

$recycleSize = [long]0
foreach ($d in $Drives) {
  $recycleSize += Get-Size (Join-Path $d '$Recycle.Bin')
}

$rows = @()
foreach ($t in $targets) {
  $size = Get-Size $t.Path
  if ($size -gt 0) {
    $rows += [pscustomobject]@{
      Category = $t.Name; Bytes = $size; Path = $t.Path
      Cleanable = $t.Clean; Admin = $t.Admin
    }
  }
}
if ($recycleSize -gt 0) {
  $rows += [pscustomobject]@{ Category = 'Recycle Bin'; Bytes = $recycleSize; Path = 'all drives'; Cleanable = $true; Admin = $false }
}

Write-Output '## Drives'
foreach ($d in $Drives) {
  $ps = Get-PSDrive -Name ($d.TrimEnd('\').TrimEnd(':')) -ErrorAction SilentlyContinue
  if ($ps) {
    $total = [long]$ps.Used + [long]$ps.Free
    Write-Output ("{0}  total {1}  free {2}  used {3}" -f $d, (Format-Size $total), (Format-Size ([long]$ps.Free)), (Format-Size ([long]$ps.Used)))
  }
}

if (-not $Clean) {
  Write-Output ''
  Write-Output '## Reclaimable'
  Write-Output 'Category                | Size     | Mode      | Admin | Path'
  Write-Output '------------------------|----------|-----------|-------|-----'
  $total = [long]0
  foreach ($r in ($rows | Sort-Object Bytes -Descending)) {
    $mode = if ($r.Cleanable) { 'delete' } else { 'manual' }
    $adm = if ($r.Admin) { 'yes' } else { 'no' }
    Write-Output ("{0,-23} | {1,-8} | {2,-9} | {3,-5} | {4}" -f $r.Category, (Format-Size $r.Bytes), $mode, $adm, $r.Path)
    if ($r.Cleanable) { $total += $r.Bytes }
  }
  Write-Output ("{0,-23} | {1,-8} |" -f 'TOTAL (auto-cleanable)', (Format-Size $total))

  if ($TopLarge) {
    Write-Output ''
    Write-Output ("## Top Large Files (>= {0} MB)" -f $MinLargeMB)
    $minBytes = [long]$MinLargeMB * 1MB
    $large = @()
    foreach ($d in $Drives) {
      $large += Get-ChildItem -LiteralPath $d -Recurse -Force -File -ErrorAction SilentlyContinue |
        Where-Object {
          $_.Length -ge $minBytes -and
          $_.FullName -notlike '*\Windows\WinSxS\*' -and
          $_.FullName -notlike '*\$Recycle.Bin\*'
        }
    }
    $top = $large | Sort-Object Length -Descending | Select-Object -First 15
    if ($top) {
      foreach ($f in $top) {
        Write-Output ("{0,-9} | {1}" -f (Format-Size $f.Length), $f.FullName)
      }
    } else {
      Write-Output ("No files >= {0} MB found." -f $MinLargeMB)
    }
  }

  if (-not [string]::IsNullOrWhiteSpace($StaleProjects) -and (Test-Path -LiteralPath $StaleProjects)) {
    Write-Output ''
    Write-Output ("## Stale Build Artifacts (> {0} days old in {1})" -f $StaleDays, $StaleProjects)
    $cutoff = (Get-Date).AddDays(-$StaleDays)
    $artifactNames = @('node_modules', 'target', '.venv', 'dist', '.next', '__pycache__')
    $stale = Get-ChildItem -LiteralPath $StaleProjects -Directory -Recurse -Force -ErrorAction SilentlyContinue |
      Where-Object { ($artifactNames -contains $_.Name) -and ($_.LastWriteTime -lt $cutoff) } |
      Select-Object -First 30
    $staleTotal = [long]0
    foreach ($dir in $stale) {
      $sz = Get-Size $dir.FullName
      if ($sz -gt 1MB) {
        $staleTotal += $sz
        Write-Output ("{0,-9} | {1} | {2}" -f (Format-Size $sz), $dir.LastWriteTime.ToString('yyyy-MM-dd'), $dir.FullName)
      }
    }
    Write-Output ("TOTAL stale artifacts: {0}" -f (Format-Size $staleTotal))
  }

  Write-Output ''
  Write-Output 'No files were deleted. To remove, re-run with: -Clean -Categories "npm cache","User temp"'
  return
}

# --- Clean mode -------------------------------------------------------------
if (-not $Categories -or $Categories.Count -eq 0) {
  Write-Output 'Refusing to clean: pass -Categories with the category names to remove.'
  exit 2
}
# -File binding hands "npm cache,User temp" over as one string
$Categories = $Categories | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ }

# never wipe the running agent's own scratch dir
$keepName = 'opencode'

if ($Recycle) {
  Add-Type -AssemblyName Microsoft.VisualBasic -ErrorAction SilentlyContinue
}

Write-Output '## Clean'
foreach ($name in $Categories) {
  $row = $rows | Where-Object { $_.Category -eq $name } | Select-Object -First 1
  if (-not $row) { Write-Output ("{0}: unknown or empty, skipped" -f $name); continue }
  if (-not $row.Cleanable) { Write-Output ("{0}: report-only, skipped (needs manual action)" -f $name); continue }

  $before = $row.Bytes
  if ($name -eq 'Recycle Bin') {
    foreach ($d in $Drives) {
      $letter = $d.TrimEnd('\').TrimEnd(':')
      Clear-RecycleBin -DriveLetter $letter -Force -ErrorAction SilentlyContinue
    }
  } else {
    $items = Get-ChildItem -LiteralPath $row.Path -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne $keepName }
    foreach ($it in $items) {
      if ($Recycle -and ([System.Management.Automation.PSTypeName]'Microsoft.VisualBasic.FileIO.FileSystem').Type) {
        try {
          if ($it.PSIsContainer) {
            [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteDirectory($it.FullName, 'OnlyErrorDialogs', 'SendToRecycleBin')
          } else {
            [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($it.FullName, 'OnlyErrorDialogs', 'SendToRecycleBin')
          }
        } catch { }
      } else {
        Remove-Item -LiteralPath $it.FullName -Recurse -Force -ErrorAction SilentlyContinue
      }
    }
  }
  $after = if ($name -eq 'Recycle Bin') { [long]0 } else { Get-Size $row.Path }
  $freed = [long]($before - $after)
  if ($freed -lt 0) { $freed = 0 }
  Write-Output ("{0}: freed {1} ({2} left, locked/in-use files skipped)" -f $name, (Format-Size $freed), (Format-Size $after))
}
