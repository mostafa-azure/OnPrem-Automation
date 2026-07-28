# PowerShell Script to Create AD Users from CSV
# 1. التأكد من تحميل موديول الـ Active Directory
Import-Module ActiveDirectory

# 2. قراءة ملف الـ CSV
$users = Import-Csv -Path "$PSScriptRoot\users-list.csv"

# 3. حلقة التكرار لإنشاء المستخدمين
foreach ($user in $users) {
    # التشيك: هل المستخدم موجود فعلاً في الـ Active Directory؟
    $existingUser = Get-ADUser -Filter "SamAccountName -eq '$($user.Username)'"
    
    if ($existingUser) {
        # لو موجود، اطبع رسالة صفراء وعدّي على اللي بعده فوراً
        Write-Host "User '$($user.Username)' already exists. Skipping..." -ForegroundColor Yellow
        continue
    }

    try {
        # لو مش موجود، كمل خطوات الإنشاء الطبيعية
        $password = ConvertTo-SecureString $user.Password -AsPlainText -Force
        
        New-ADUser -Name $user.Name `
                   -SamAccountName $user.Username `
                   -UserPrincipalName "$($user.Username)test.local" `
                   -Path $user.OU `
                   -AccountPassword $password `
                   -Enabled $true `
                   -ChangePasswordAtLogon $false
                   
        Write-Host "Successfully created user: $($user.Name)" -ForegroundColor Green
    }
    catch {
        Write-Warning "Failed to create user $($user.Name): $_"
    }
}