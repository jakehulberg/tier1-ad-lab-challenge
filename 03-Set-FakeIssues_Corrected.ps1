# Lock Grace Lin's account (simulate repeated login failures)
Get-ADUser -Filter {Name -eq "Grace Lin"} | Lock-ADAccount

# Set incorrect display name for Carlos Mendoza
Set-ADUser -Identity (Get-ADUser -Filter {Name -eq "Carlos Mendoza"}) -DisplayName "Carlos Mendoza"

# Remove Timothy James from printer access group to simulate missing printer
Remove-ADGroupMember -Identity "Printer Access - Dallas" -Members (Get-ADUser -Filter {Name -eq "Timothy James"}) -Confirm:$false

# Remove Marcus Lee from 'Remote Only' group
Remove-ADGroupMember -Identity "Remote Only" -Members (Get-ADUser -Filter {Name -eq "Marcus Lee"}) -Confirm:$false

# Set incorrect display name for John Rivera
Set-ADUser -Identity (Get-ADUser -Filter {Name -eq "John Rivera"}) -DisplayName "Jon River"

# Move Sara Bennett to wrong OU (simulate department transfer not reflected)
$sara = Get-ADUser -Filter {Name -eq "Sara Bennett"}
Move-ADObject -Identity $sara.DistinguishedName -TargetPath "OU=RemoteStaff,DC=lab,DC=local"

# Remove Ryan Knox from All Employees distribution group
Remove-ADGroupMember -Identity "All Employees" -Members (Get-ADUser -Filter {Name -eq "Ryan Knox"}) -Confirm:$false

# Remove Erica Stone from Dallas printer group to simulate permission issue
Remove-ADGroupMember -Identity "Printer Access - Dallas" -Members (Get-ADUser -Filter {Name -eq "Erica Stone"}) -Confirm:$false

# Remove Jenny Moore and Lucas Black from all groups except Domain Users
foreach ($name in @("Jenny Moore", "Lucas Black")) {
    $user = Get-ADUser -Filter {Name -eq $name}
    Get-ADPrincipalGroupMembership $user | Where-Object { $_.Name -ne "Domain Users" } | ForEach-Object {
        Remove-ADGroupMember -Identity $_.SamAccountName -Members $user.SamAccountName -Confirm:$false
    }
}

# Simulate GPO misconfiguration for Olivia Ford by breaking link
$oliviaOU = (Get-ADUser -Filter {Name -eq "Olivia Ford"}).DistinguishedName -replace '^CN=.*?,', ''
Get-GPO -All | ForEach-Object { Set-GPLink -Name $_.DisplayName -Target $oliviaOU -LinkEnabled No }

# Disable 2 random users (simulate HR needing cleanup — viewer must identify and take action)
Disable-ADAccount -Identity (Get-ADUser -Filter {Name -eq "Zachary West"})
Disable-ADAccount -Identity (Get-ADUser -Filter {Name -eq "Natalie Park"})

# Note: Do NOT disable Beth Yoon or create Mason Green — those are user tasks.