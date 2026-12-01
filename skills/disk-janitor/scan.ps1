#Requires -Version 5.1
<#
  disk-janitor — report reclaimable space per drive, optionally clean after confirmation.
  Default = read-only scan. Nothing is deleted unless -Clean and -Categories are both given.
#>
[CmdletBinding()]
param(
  [string[]]$Drives = @(),
  [switch]$Clean,
  [string[]]$Categories = @()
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
  @{ Name = 'npm cache';              Path = "$env:LOCALAPPDATA\npm-cache";                                         Clean = $true;  Admin = $false }
  @{ Name = 'pip cache';              Path = "$env:LOCALAPPDATA\pip\Cache";                                         Clean = $true;  Admin = $false }
  @{ Name = 'uv cache';               Path = $(if ($env:UV_CACHE_DIR) { $env:UV_CACHE_DIR } else { "$env:LOCALAPPDATA\uv\cache" }); Clean = $true; Admin = $false }
  @{ Name = 'Crash dumps';            Path = "$env:LOCALAPPDATA\CrashDumps";                                        Clean = $true;  Admin = $false }
  @{ Name = 'Windows.old';            Path = "$env:SystemDrive\Windows.old";                                        Clean = $false; Admin = $true }
  @{ Name = 'Hibernation file';       Path = "$env:SystemDrive\hiberfil.sys";                                       Clean = $false; Admin = $false }
)

# Report-only folders on each drive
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
  $ps = Get-PSDrive -Name ($d.TrimEnd('\').TrimEnd(':'))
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
    $mode = 'delete'
    if (-not $r.Cleanable) { $mode = 'manual' }
    $adm = 'no'; if ($r.Admin) { $adm = 'yes' }
    Write-Output ("{0,-23} | {1,-8} | {2,-9} | {3,-5} | {4}" -f $r.Category, (Format-Size $r.Bytes), $mode, $adm, $r.Path)
    if ($r.Cleanable) { $total += $r.Bytes }
  }
  Write-Output ("{0,-23} | {1,-8} |" -f 'TOTAL (auto-cleanable)', (Format-Size $total))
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

# never wipe the running agent's own scratch dir (name match: %TEMP% may be an 8.3 short path)
$keepName = 'opencode'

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
    Get-ChildItem -LiteralPath $row.Path -Force -ErrorAction SilentlyContinue |
      Where-Object { $_.Name -ne $keepName } |
      Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
  }
  $after = if ($name -eq 'Recycle Bin') { [long]0 } else { Get-Size $row.Path }
  $freed = [long]($before - $after)
  if ($freed -lt 0) { $freed = 0 }
  Write-Output ("{0}: freed {1} ({2} left, locked/in-use files skipped)" -f $name, (Format-Size $freed), (Format-Size $after))
}
