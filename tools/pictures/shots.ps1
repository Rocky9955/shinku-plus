# Takes the pictures of the README and the website, in a window that is never shown:
#   tools/pictures/shots.ps1 -Exe Shinku.exe -Demo FOLDER -Out docs
# FOLDER is what tools/pictures/demo.py made. They are 1440 x 900 points at 125%.
param([Parameter(Mandatory)][string]$Exe, [Parameter(Mandatory)][string]$Demo, [Parameter(Mandatory)][string]$Out)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/../test/hidden-window.ps1"
# The CI runners have no GPU, so Direct3D has to draw in software there.
if ($env:CI) { $env:BLOOD_UI_FORCE_WARP = '1' }

# Numbers and liquid move to where they belong, which takes a while without a GPU.
function Wait-Still($w) {
    for ($i = 0; $i -lt 60; $i++) { if ($w.Pictures(4, 300) -eq 1) { return } }
    throw 'The window does not come to rest'
}

# Clicks the places one after another, and then takes the picture.
function Save-Picture([string]$Name, [int[][]]$Clicks) {
    # Without --picture each of them says how long its own scan took.
    $w = Open-TestWindow $Exe "`"$Demo`" --picture"
    try {
        if ($w.Scale -ne 1.25) { throw "The display is at $($w.Scale * 100)%, not at 125%" }
        $w.ResizeClient(1800, 1125)
        Start-Sleep -Seconds 2
        Wait-Still $w
        foreach ($at in $Clicks) { $w.Click($at[0], $at[1]); Start-Sleep -Milliseconds 300; Wait-Still $w }
        if ($w.Client.W -ne 1800 -or $w.Client.H -ne 1125) { throw "The window has $($w.Client.W) x $($w.Client.H) pixels" }
        Save-Shot $w (Join-Path $Out $Name)
    } finally { $w.Dispose() }
    Write-Host "took $Name"
}

Save-Picture 'shinku.png' @()
# The category Browsers, and then "Matches only" above the map.
Save-Picture 'browsers.png' @((1540, 602), (1316, 90))
