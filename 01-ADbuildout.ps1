# Define OUs
$branches = @("Headquarters", "DallasOffice", "RemoteStaff")
foreach ($branch in $branches) {
    if (-not (Get-ADOrganizationalUnit -Filter "Name -eq '$branch'")) {
        New-ADOrganizationalUnit -Name $branch -Path "DC=lab,DC=local"
    }
}

# Create Security Groups
$groups = @(
    "HR Team", "IT Admins", "Sales Team", "All Staff",
    "Remote Only", "Printer Access - HQ", "Printer Access - Dallas"
)
foreach ($group in $groups) {
    if (-not (Get-ADGroup -Filter "Name -eq '$group'")) {
        New-ADGroup -Name $group -GroupScope Global -GroupCategory Security -Path "OU=Headquarters,DC=lab,DC=local"
    }
}

# Create Distribution Groups
$distros = @("All Employees", "Announcements Only")
foreach ($d in $distros) {
    if (-not (Get-ADGroup -Filter "Name -eq '$d'")) {
        New-ADGroup -Name $d -GroupScope Global -GroupCategory Distribution -Path "OU=Headquarters,DC=lab,DC=local"
    }
}

# Sample names (75)
$names = @(
    "Carlos Mendoza","Ana Salas","Timothy James","Grace Lin","Beth Yoon","Marcus Lee","Sara Bennett","Pablo Diaz","Lila Chang","John Rivera",
    "Erica Stone","Ryan Knox","Amanda Cruz","Zachary West","Natalie Park","Victor Lin","Jenny Moore","Lucas Black","Isla Turner","Mason Green",
    "Olivia Ford","Daniel Hughes","Sophia Ray","Noah Hart","Emily Drake","Liam Snow","Chloe Miles","Ethan Scott","Madison Page","Aiden Cook",
    "Abigail Dean","Logan Hill","Mila Chen","Benjamin Ross","Aria Fox","Sebastian Lane","Ella Graham","Jack Ward","Avery Bell","Elijah Chase",
    "Scarlett Neal","James Wolfe","Zoe Nash","Alexander Roy","Camila Boyd","Henry King","Layla Cross","Jacob Snow","Stella Wren","David Lee",
    "Hazel Kim","Owen Blake","Samantha Wells","Julian Frost","Penelope Ash","Matthew Dale","Nora Bloom","Andrew Clay","Luna Beck","Caleb Pike",
    "Audrey Hale","Nathan Gill","Sadie Holt","Isaac Moon","Skylar Webb","Levi Knox","Violet Yang","Gabriel Wells","Ellie King","Christian Long",
    "Nova Lee","Hudson White","Claire Shaw","Brayden Nash","Lucy Chen"
)

# Create 75 Users
foreach ($fullname in $names) {
    $first, $last = $fullname -split ' '
    $username = ($first.Substring(0,1) + $last).ToLower()
    $upn = "$username@lab.local"
    $branch = Get-Random -InputObject $branches
    $ouPath = "OU=$branch,DC=lab,DC=local"

    if (-not (Get-ADUser -Filter "SamAccountName -eq '$username'")) {
        New-ADUser -Name "$first $last" `
            -GivenName $first `
            -Surname $last `
            -SamAccountName $username `
            -UserPrincipalName $upn `
            -DisplayName "$first $last" `
            -AccountPassword (ConvertTo-SecureString "P@ssword123!" -AsPlainText -Force) `
            -Enabled $true `
            -Path $ouPath
    }
}
