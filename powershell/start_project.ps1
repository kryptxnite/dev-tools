<#
.SYNOPSIS
	Dev-Tools: Running a Django Project with Automation.

.DESCRIPTION
	The script opens the project in File Explorer and VSCode, activates the virtual environment (if any), and starts the Django server. The project path is saved for future runs.

.PARAMETER ProjectPath
    Optional project path. If not provided, the saved path from psconfig.txt is used.
#>

param(
	[string]$ProjectPath
)

# Path to the configuration file where the project path is stored
$configFile = "$PSScriptRoot\psconfig.txt"

# Defining the path to the project
if (-not $ProjectPath) {
	if (Test-Path $configFile) {
		$ProjectPath = Get-Content $configFile
	} else {
		$ProjectPath = Read-Host "Enter path to your project"
		Set-Content -Path $ConfigFile -Value $ProjectPath
	}
} else {
	# Saving the transferred path for future launches
	Set-Content -Path $configFile -Value $ProjectPath
}

# Checking that the path exists
if (-not (Test-Path $ProjectPath)) {
	Write-Host "Project path not found: $ProjectPath" -ForegroundColor Red
	exit
}

# Go to the project directory
Set-Location -Path $ProjectPath
Write-Host "Current path: $ProjectPath" -Foregroundcolor Green

# Open Explorer
explorer .

# Open VSCode
if (Get-Command code -ErrorAction SilentlyContinue) {
	code .
} else {
	Write-Host "VSCode not found in PATH. Skipping opening." -ForegroundColor Yellow
}

# Checking the virtual environment
$venvPath = Join-Path $ProjectPath "env"
if (Test-Path $venvPath) {
	Write-Host "Virtual environment found. Activating..." -ForegroundColor Green
	& "$venvPath\Scripts\Activate.ps1"
} else {
	Write-Host "Virtual environment not found. Skipping activation." -ForegroundColor Yellow
}

# Run the Django server if manage.py exists.
$managePy = Join-Path $ProjectPath "manage.py"
if (Test-Path $managePy) {
	Write-Host "Starting Django server..." -ForegroundColor Green
	python manage.py runserver
} else {
	Write-Host "File manage.py not found. Server fails to start." -ForegroundColor Yellow
}
