# PowerShell Script to Create AD Users from CSV
Import-Module ActiveDirectory

# قراءة بيانات الموظفين من ملف الـ CSV
$users = Import-Csv -Path "$PSScriptRoot\users-list.csv"

# تحديد الباسورد الافتراضي الموحد للجميع لأسباب أمنية
$defaultPassword = ConvertTo-SecureString "Welcome@2026!" -AsPlainText -Force

foreach ($user in $users) {
    # التأكد هل المستخدم موجود مسبقاً في الدومين ولا لأ
    $existingUser = Get-ADUser -Filter "SamAccountName -eq '$($user.Username)'"

    if ($existingUser) {
        Write-Host "User '$($user.Username)' already exists. Skipping..." -ForegroundColor Yellow
        continue
    }

    try {
        # إنشاء المستخدم الجديد وإجباره على تغيير الباسورد في أول دخول
        New-ADUser -Name $user.Name `
            -SamAccountName $user.Username `
            -UserPrincipalName "$($user.Username)test.local" `
            -Path $user.OU `
            -AccountPassword $defaultPassword `
            -Enabled $true `
            -ChangePasswordAtLogon $true

        Write-Host "Successfully created user: $($user.Name)" -ForegroundColor Green
    } catch {
        Write-Warning "Failed to create user $($user.Name): $_"
    }
}