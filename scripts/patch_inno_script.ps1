param(
  [Parameter(Mandatory = $true)][string]$IssPath,
  [Parameter(Mandatory = $true)][string]$ExtrasDir,
  [string]$FullUninstallerExe = ''
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path $IssPath)) {
  throw "ISS script not found: $IssPath"
}

function Add-SectionLines {
  param(
    [string]$Content,
    [string]$SectionName,
    [string[]]$Lines
  )
  if ($Lines.Count -eq 0) { return $Content }
  $block = ($Lines -join "`r`n") + "`r`n"
  $escaped = [regex]::Escape("[$SectionName]")
  if ($Content -match "(?m)^$escaped\r?\n") {
    return [regex]::Replace($Content, "(?m)^($escaped\r?\n)", ("`$1" + $block), 1)
  }
  return $Content.TrimEnd() + "`r`n`r`n[$SectionName]`r`n" + $block
}

$resolvedExtras = [System.IO.Path]::GetFullPath($ExtrasDir)
$content = Get-Content -Path $IssPath -Raw

# Allow silent updates to install properly
$content = $content -replace ' skipifsilent', ''

# Fix inno_bundle executable name mismatch (package name is 'anymex', binary is 'anymez.exe')
$content = $content -replace '\{app\}\\anymex\.exe', '{app}\anymez.exe'

# Force-close running anymez.exe during in-place upgrades so locked DLLs can be replaced
if ($content -notmatch '(?m)^CloseApplications=') {
  $content = $content -replace '(\[Setup\]\r?\n)', "`$1CloseApplications=force`r`nRestartApplications=no`r`n"
}

# Bundle AnymeZ extras (bin, Shaders, yt-dlp) if present in the portable app folder
$fileLines = @()
foreach ($folder in @('bin', 'Shaders', 'yt-dlp')) {
  $src = Join-Path $resolvedExtras $folder
  if (Test-Path $src) {
    $fileLines += "Source: `"$src\*`"; DestDir: `"{app}\$folder`"; Flags: ignoreversion recursesubdirs createallsubdirs"
  }
}

# Bundle the full-clean uninstaller launcher EXE alongside unins000.exe
$iconLines = @()
if ($FullUninstallerExe -and (Test-Path $FullUninstallerExe)) {
  $resolvedFullUnins = [System.IO.Path]::GetFullPath($FullUninstallerExe)
  $fileLines += "Source: `"$resolvedFullUnins`"; DestDir: `"{app}`"; Flags: ignoreversion"
  $iconLines += 'Name: "{group}\Uninstall AnymeZ"; Filename: "{uninstallexe}"'
  $iconLines += 'Name: "{group}\Uninstall AnymeZ (Full Clean)"; Filename: "{app}\Uninstall-AnymeZ-Full.exe"'
  Write-Host "Bundled Uninstall-AnymeZ-Full.exe and Start Menu uninstall shortcuts"
} else {
  Write-Warning "Uninstall-AnymeZ-Full.exe not provided or not found: $FullUninstallerExe"
}

$content = Add-SectionLines -Content $content -SectionName 'Files' -Lines $fileLines
$content = Add-SectionLines -Content $content -SectionName 'Icons' -Lines $iconLines

# Always remove runtime WebView2 folder inside {app} on uninstall (app cache, not user data)
$content = Add-SectionLines -Content $content -SectionName 'UninstallDelete' -Lines @(
  'Type: filesandordirs; Name: "{app}\anymez.exe.WebView2"'
)

# Add Pascal Script support for full clean uninstall when invoked with /CLEAN=1
if ($content -notmatch 'procedure CurUninstallStepChanged') {
  $codeBlock = @'

[Code]
function IsCleanUninstall(): Boolean;
begin
  Result := ExpandConstant('{param:CLEAN|0}') = '1';
end;

function InitializeUninstall(): Boolean;
var
  ResultCode: Integer;
begin
  // Ensure anymez.exe is closed so locked DLLs and database files can be removed.
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/F /IM anymez.exe', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  Sleep(300);
  Result := True;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if (CurUninstallStep = usPostUninstall) and IsCleanUninstall() then
  begin
    // Remove all AnymeZ user data folders when running Uninstall AnymeZ (Full Clean)
    DelTree(ExpandConstant('{userdocs}\AnymeZ'), True, True, True);
    DelTree(ExpandConstant('{userappdata}\com.example\AnymeZ'), True, True, True);
    DelTree(ExpandConstant('{localappdata}\anymez.exe.WebView2'), True, True, True);
    DelTree(ExpandConstant('{app}\anymez.exe.WebView2'), True, True, True);
    DelTree(ExpandConstant('{app}'), True, True, True);
  end;
end;
'@
  $content = $content.TrimEnd() + "`r`n" + $codeBlock + "`r`n"
  Write-Host "Added Inno [Code] clean-uninstall handler (/CLEAN=1)"
}

Set-Content -Path $IssPath -Value $content -NoNewline
Write-Host "Patched $IssPath ($($fileLines.Count) extra file entry/entries)"
