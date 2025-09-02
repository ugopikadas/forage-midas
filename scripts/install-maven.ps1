# Installer script: download and install Apache Maven for current session and run mvn test
$ErrorActionPreference = 'Stop'

$version = '3.9.6'
# try primary CDN first, fall back to archive if needed
$urls = @(
    "https://dlcdn.apache.org/maven/maven-3/$version/binaries/apache-maven-$version-bin.zip",
    "https://archive.apache.org/dist/maven/maven-3/$version/binaries/apache-maven-$version-bin.zip"
)
$zip = Join-Path $env:TEMP "apache-maven-$version-bin.zip"
$installDir = "C:\Program Files\apache-maven-$version"
$localFallback = Join-Path (Get-Location) "apache-maven-$version"

Write-Output "Maven version to install: $version"
Write-Output "Download URL: $baseUrl"

try {
    if (-not (Test-Path $installDir)) {
        # attempt downloads
        $downloaded = $false
        foreach ($u in $urls) {
            Write-Output "Attempting download from: $u"
            try {
                Invoke-WebRequest -Uri $u -OutFile $zip -UseBasicParsing -ErrorAction Stop
                $downloaded = $true
                Write-Output "Downloaded from $u"
                break
            } catch {
                Write-Output "Download failed from $u"
                Write-Output $_.Exception.Message
            }
        }
        if (-not $downloaded) { throw "All download attempts failed." }

        Write-Output "Extracting zip..."
        $tempExtract = Join-Path $env:TEMP "apache-maven-$version"
        if (Test-Path $tempExtract) { Remove-Item -Recurse -Force $tempExtract }
        Expand-Archive -Path $zip -DestinationPath $env:TEMP -Force

    Write-Output "Attempting to move to $installDir (may require admin)."
        try {
            Move-Item -Path $tempExtract -Destination $installDir -Force
            Write-Output "Installed Maven to $installDir"
        } catch {
            Write-Output "Moving to Program Files failed (permission). Falling back to project directory $localFallback"
            if (Test-Path $localFallback) { Remove-Item -Recurse -Force $localFallback }
            Move-Item -Path $tempExtract -Destination $localFallback -Force
            $installDir = $localFallback
            Write-Output "Installed Maven to $installDir"
        }
    } else {
        Write-Output "Maven already installed in $installDir"
    }

    # Update PATH for current session
    $env:Path = "$installDir\bin;" + $env:Path
    Write-Output "Using mvn from: "
    Get-Command mvn | ForEach-Object { Write-Output $_.Source }

    Write-Output "mvn -v output:" 
    mvn -v

    Write-Output "Running mvn test (this may take a while)..."
    mvn test

} catch {
    Write-Output "ERROR: $_"
    exit 1
} finally {
    # Cleanup downloaded zip
    if (Test-Path $zip) { Remove-Item -Force $zip }
}
