# Release-Port

A small PowerShell utility that checks which process is listening on a TCP port and, with your confirmation, force-stops that process to free the port.

## Requirements

- Windows with Windows PowerShell or PowerShell and the `NetTCPIP` module available.
- An elevated PowerShell session (Run as Administrator). The script exits if it is not run as an administrator.

## Usage

Open PowerShell as Administrator, change to the directory containing the script, and run:

```powershell
.\Release-Port.ps1 -Port 8080
```

Replace `8080` with the TCP port you want to check. The script reports the listening process and asks whether to terminate it. Enter `Y` to force-stop the process, or any other response to leave it running.

## Notes

- Only TCP connections in the `Listen` state are checked.
- If more than one process is listening on the port, the script selects the first process returned by `Get-NetTCPConnection`.
- Terminating a process can interrupt its work or cause data loss. Confirm the process name and path before answering `Y`.
- If no listening process is found, the script reports that the port is not in use.

## License

No license has been specified yet. Unless a license is added, standard copyright restrictions apply.
