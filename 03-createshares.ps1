# Create base share folder
New-Item -Path "C:\\Shares" -ItemType Directory -Force

# Define shares and their access groups
$shares = @(
    @{ Name = "Sales"; Path = "C:\\Shares\\Sales"; Group = "Sales Team" },
    @{ Name = "Interns"; Path = "C:\\Shares\\Interns"; Group = "Interns" },
    @{ Name = "HR"; Path = "C:\\Shares\\HR"; Group = "HR Team" }
)

# Create AD group 'Interns' if missing
if (-not (Get-ADGroup -Filter "Name -eq 'Interns'")) {
    New-ADGroup -Name "Interns" -GroupScope Global -GroupCategory Security -Path "OU=Headquarters,DC=lab,DC=local"
}

foreach ($share in $shares) {
    # Create folder
    New-Item -Path $share.Path -ItemType Directory -Force

    # Create SMB share with appropriate permissions
    if (-not (Get-SmbShare -Name $share.Name -ErrorAction SilentlyContinue)) {
        New-SmbShare -Name $share.Name -Path $share.Path -FullAccess $share.Group
    }

    # Set NTFS permissions
    $acl = Get-Acl $share.Path
    $identity = "$($share.Group)"
    $access = [System.Security.AccessControl.FileSystemRights]::Modify
    $inherit = [System.Security.AccessControl.InheritanceFlags]::ContainerInherit, [System.Security.AccessControl.InheritanceFlags]::ObjectInherit
    $propagation = [System.Security.AccessControl.PropagationFlags]::None
    $rule = New-Object System.Security.AccessControl.FileSystemAccessRule($identity, $access, $inherit, $propagation, "Allow")
    $acl.SetAccessRule($rule)
    Set-Acl $share.Path $acl
}
