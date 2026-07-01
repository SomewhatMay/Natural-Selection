# merge-cs.ps1
# Run from project root. Produces all-code.txt containing every .cs file under ./src.
# Example: .\merge-cs.ps1

$root = (Get-Location).Path
$srcDir = Join-Path $root 'src'
if (-not (Test-Path $srcDir)) {
    Write-Error "src directory not found at: $srcDir"
    exit 1
}

$outFile = Join-Path $root 'all-code.txt'

# Create/overwrite output with a small header
$header = @(
    "# Consolidated C# source files"
    "# Root: $root"
    ("# Generated: {0}" -f (Get-Date -Format u))
    ""
) -join "`r`n"
Set-Content -Path $outFile -Value $header -Encoding UTF8

Get-ChildItem -Path $srcDir -Recurse -Filter '*.cs' -File |
    Sort-Object FullName |
    ForEach-Object {
        $full = $_.FullName
        # compute relative path and normalize to forward slashes (e.g. src/Main.cs)
        $relative = $full.Substring($root.Length + 1).Replace('\','/')

        Add-Content -Path $outFile -Value "----- BEGIN FILE: $relative -----" -Encoding UTF8
        Add-Content -Path $outFile -Value "PATH: $relative" -Encoding UTF8
        Add-Content -Path $outFile -Value "" -Encoding UTF8

        # append file contents (preserve newlines)
        Get-Content -LiteralPath $full -Raw | Add-Content -Path $outFile -Encoding UTF8

        Add-Content -Path $outFile -Value "`n----- END FILE: $relative -----`n" -Encoding UTF8
    }

Write-Host "Wrote all .cs files from '$srcDir' into '$outFile'."
