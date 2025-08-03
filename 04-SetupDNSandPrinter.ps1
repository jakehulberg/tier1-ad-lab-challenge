# Variables
$dcIP = (Get-NetIPAddress -AddressFamily IPv4 -InterfaceAlias "Ethernet" | Where-Object { $_.IPAddress -ne '127.0.0.1' }).IPAddress

# Add A records
Add-DnsServerResourceRecordA -Name "hq-fileserver" -ZoneName "lab.local" -IPv4Address $dcIP
Add-DnsServerResourceRecordA -Name "dc01" -ZoneName "lab.local" -IPv4Address $dcIP

# Add fake printer port and printer
Add-PrinterPort -Name "FakePort" -PrinterHostAddress "127.0.0.1"
Add-Printer -Name "HQ-Printer" -PortName "FakePort" -DriverName "Microsoft XPS Document Writer"
Set-Printer -Name "HQ-Printer" -Shared $true -ShareName "HQ-Printer"