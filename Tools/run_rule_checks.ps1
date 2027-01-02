<#
.SYNOPSIS
Runs every rule check without a window, and reports pass or fail.

.DESCRIPTION
Copies the project to a temporary folder, imports it there, and runs
Scenes/Checks/rule_checks.tscn. The project itself is never changed. Uncommitted
changes are included. The copy is deleted at the end.
Exits with code 0 if every check passed. Exits with code 1 if one failed, or if
the checks couldn't start or didn't finish in time.

.EXAMPLE
powershell -ExecutionPolicy Bypass -File Tools/run_rule_checks.ps1
#>

#region For your code

param(
    # The Godot 4.8 program to run. The default is the Steam copy.
    [string]$GodotPath = "C:\Program Files (x86)\Steam\steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe",
    # Seconds the checks may take, not counting the import, before they fail.
    [int]$TimeoutSeconds = 60
)

#endregion

#region Internal

$ErrorActionPreference = "Stop"

# Scenes/Checks/rule_checks.tscn
$ChecksSceneUid = "uid://cjg6854r2hdyt"
$ImportTimeoutSeconds = 300
# Robocopy's exit codes from here up mean that something wasn't copied.
$RobocopyFailureCode = 8

$projectFolder = Split-Path -Parent $PSScriptRoot
$copyFolder = Join-Path ([IO.Path]::GetTempPath()) ("pocket_wizards_checks_" + [guid]::NewGuid())
$outputFile = Join-Path $copyFolder "checks_output.txt"
$errorFile = Join-Path $copyFolder "checks_errors.txt"

# Runs Godot on the copy and returns its exit code, or stops it and throws if it
# takes too long.
function Invoke-GodotOnCopy([string]$GodotArguments, [int]$SecondsAllowed) {
    $godot = Start-Process -FilePath $GodotPath -PassThru -NoNewWindow `
        -ArgumentList "--headless --path `"$copyFolder`" $GodotArguments" `
        -RedirectStandardOutput $outputFile -RedirectStandardError $errorFile
    # Reading the handle now is what makes ExitCode available later.
    $null = $godot.Handle
    if (-not $godot.WaitForExit($SecondsAllowed * 1000)) {
        $godot.Kill()
        $godot.WaitForExit()
        Get-Content $outputFile, $errorFile | Out-Host
        throw "Godot didn't finish within $SecondsAllowed seconds."
    }
    return $godot.ExitCode
}

$hasPassed = $false
try {
    if (-not (Test-Path -LiteralPath $GodotPath)) {
        throw "Godot isn't at $GodotPath. Pass its location with -GodotPath."
    }

    # .claude holds worktrees, which are whole copies of the project.
    robocopy $projectFolder $copyFolder /E /XD .git .godot .claude Builds /XF .git /NFL /NDL /NJH /NJS /NP | Out-Null
    if ($LASTEXITCODE -ge $RobocopyFailureCode) {
        throw "Copying the project failed with robocopy code $LASTEXITCODE."
    }

    # Import can exit with an error on harmless warnings, so its code is ignored. A
    # real problem shows up when the checks run.
    $null = Invoke-GodotOnCopy "--import" $ImportTimeoutSeconds

    $exitCode = Invoke-GodotOnCopy $ChecksSceneUid $TimeoutSeconds
    $output = @(Get-Content $outputFile)
    $output + @(Get-Content $errorFile) | Out-Host
    # Needing the PASSED line too means a scene that never ran can't count as a pass.
    $hasPassed = ($exitCode -eq 0) -and ($output -match "^PASSED:")
    if (-not $hasPassed -and -not ($output -match "^FAILED:")) {
        Write-Host "FAILED: the checks didn't run."
    }
}
catch {
    Write-Host "FAILED: $_"
}
finally {
    if (Test-Path -LiteralPath $copyFolder) {
        Remove-Item -LiteralPath $copyFolder -Recurse -Force -ErrorAction Continue
    }
}

if ($hasPassed) { exit 0 } else { exit 1 }

#endregion
