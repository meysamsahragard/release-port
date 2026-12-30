<#
.SYNOPSIS
    Releases a specific TCP port by terminating the process using it.

.DESCRIPTION
    This script identifies which process is using a specified TCP port and gives
    the option to terminate that process to free up the port.

.PARAMETER Port
    The TCP port number you want to release.

.EXAMPLE
    .\Release-Port.ps1 -Port 8080
    Checks which process is using port 8080 and offers to terminate it.
#>

param (
    [Parameter(Mandatory=$true)]
    [int]$Port
)

# Require admin privileges
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "This script requires administrator privileges." -ForegroundColor Red
    Write-Host "Please run PowerShell as Administrator and execute the script again."
    exit 1
}

Write-Host "Checking for processes using port $Port..."

# Get the process using the specified port
$processInfo = Get-NetTCPConnection -LocalPort $Port -State Listen | Select-Object OwningProcess -First 1

if ($processInfo) {
    $processId = $processInfo.OwningProcess
    $process = Get-Process -Id $processId -ErrorAction SilentlyContinue
    
    if ($process) {
        Write-Host "Port $Port is being used by:" -ForegroundColor Yellow
        Write-Host "Process ID: $($process.Id)"
        Write-Host "Process Name: $($process.Name)"
        Write-Host "Process Path: $($process.Path)"
        
        $confirmation = Read-Host "Do you want to terminate this process to free the port? (Y/N)"
        
        if ($confirmation -eq 'Y' -or $confirmation -eq 'y') {
            try {
                Stop-Process -Id $process.Id -Force
                Write-Host "Process $($process.Id) has been terminated. Port $Port should now be free." -ForegroundColor Green
            }
            catch {
                Write-Host "Failed to terminate process $($process.Id): $_" -ForegroundColor Red
            }
        }
        else {
            Write-Host "Process was not terminated. Port remains in use." -ForegroundColor Yellow
        }
    }
    else {
        Write-Host "Found process ID $processId using port $Port, but couldn't retrieve process details." -ForegroundColor Yellow
    }
}
else {
    Write-Host "No processes found listening on port $Port." -ForegroundColor Green
}

Write-Host "Port check completed."
