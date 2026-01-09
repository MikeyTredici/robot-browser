# Robot Framework Test Runner
# Simplifies running tests with different environment configurations
#
# Usage:
#   .\run-tests.ps1                          # Run all tests in dev environment (default)
#   .\run-tests.ps1 staging                  # Run all tests in staging environment
#   .\run-tests.ps1 dev authentication       # Run authentication suite in dev
#   .\run-tests.ps1 dev "" smoke            # Run only smoke-tagged tests in dev

param(
    [Parameter(Position=0)]
    [ValidateSet('dev', 'staging')]
    [string]$Environment = "dev",

    [Parameter(Position=1)]
    [string]$Suite = "tests/",

    [Parameter(Position=2)]
    [string]$Tags = ""
)

# Configuration
$OutputDir = "results/$Environment"

# Build the robot command
# Note: ENVIRONMENT variable is used by common_imports.resource to load the correct YAML
$RobotCommand = "robot --variable ENVIRONMENT:$Environment --outputdir `"$OutputDir`""

# Add tags if specified
if ($Tags) {
    $RobotCommand += " --include $Tags"
}

# Add suite path
$RobotCommand += " $Suite"

# Display what we're running
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Robot Framework Test Execution" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Environment : " -NoNewline
Write-Host $Environment -ForegroundColor Green
Write-Host "Suite       : " -NoNewline
Write-Host $Suite -ForegroundColor Yellow
if ($Tags) {
    Write-Host "Tags        : " -NoNewline
    Write-Host $Tags -ForegroundColor Yellow
}
Write-Host "Output Dir  : " -NoNewline
Write-Host $OutputDir -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Execute the command
Invoke-Expression $RobotCommand

# Display results summary
$ExitCode = $LASTEXITCODE
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan

if ($ExitCode -eq 0) {
    Write-Host "Tests PASSED" -ForegroundColor Green
    Write-Host ""
    Write-Host "View results:" -ForegroundColor White
    Write-Host "  Log    : $OutputDir/log.html" -ForegroundColor Yellow
    Write-Host "  Report : $OutputDir/report.html" -ForegroundColor Yellow
} else {
    Write-Host "Tests FAILED (Exit code: $ExitCode)" -ForegroundColor Red
    Write-Host ""
    Write-Host "View results:" -ForegroundColor White
    Write-Host "  Log    : $OutputDir/log.html" -ForegroundColor Yellow
    Write-Host "  Report : $OutputDir/report.html" -ForegroundColor Yellow
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Exit with the same code as robot
exit $ExitCode
