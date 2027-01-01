$ErrorActionPreference = 'Stop'

$PluginName = 'ICO64.8BI'
$ExpectedMD5 = 'F36684DD5708A1ED150AA6BF13E5B3F4'
$FallbackPhotoshop = 'D:\Adobe\Adobe Photoshop 2027'
$BundledPlugin = Join-Path $PSScriptRoot $PluginName

function Write-Section([string]$Title) {
    Write-Host ''
    Write-Host ('=' * 60) -ForegroundColor DarkGray
    Write-Host $Title -ForegroundColor Cyan
    Write-Host ('=' * 60) -ForegroundColor DarkGray
}

function Find-PluginFiles([string]$Root) {
    try {
        if (Test-Path -LiteralPath $Root -PathType Leaf) {
            $item = Get-Item -LiteralPath $Root -ErrorAction Stop
            if ($item.Name -ieq $PluginName) { return @($item) }
            return @()
        }

        if (Test-Path -LiteralPath $Root -PathType Container) {
            $direct = Join-Path $Root $PluginName
            if (Test-Path -LiteralPath $direct -PathType Leaf) {
                return @(Get-Item -LiteralPath $direct -ErrorAction Stop)
            }
            return @(Get-ChildItem -LiteralPath $Root -Filter $PluginName -File -Recurse -ErrorAction SilentlyContinue)
        }
        return @()
    }
    catch {
        return @()
    }
}

function Select-Plugin([array]$Files) {
    $unique = @($Files | Sort-Object -Property FullName -Unique)

    if ($unique.Count -eq 0) { return $null }
    if ($unique.Count -eq 1) { return $unique[0] }

    Write-Host ''
    Write-Host '找到多个 ICO64.8BI，请输入序号选择：' -ForegroundColor Yellow
    for ($i = 0; $i -lt $unique.Count; $i++) {
        Write-Host ("[{0}] {1}" -f ($i + 1), $unique[$i].FullName)
    }

    while ($true) {
        $answer = Read-Host '请输入序号（输入 Q 取消）'
        if ($answer -match '^(q|Q)$') { return $null }

        $number = 0
        if ([int]::TryParse($answer, [ref]$number) -and $number -ge 1 -and $number -le $unique.Count) {
            return $unique[$number - 1]
        }
        Write-Host '序号无效，请重新输入。' -ForegroundColor Yellow
    }
}

function Search-DriveLetters([string[]]$Letters) {
    $fixedDrives = @(Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' -ErrorAction Stop)
    $found = @()

    foreach ($letter in ($Letters | Select-Object -Unique)) {
        $drive = $fixedDrives | Where-Object { $_.DeviceID -ieq ($letter + ':') } | Select-Object -First 1
        if (-not $drive) {
            Write-Host ("跳过 {0}:，该盘不存在或不是本机固定磁盘。" -f $letter) -ForegroundColor Yellow
            continue
        }

        $root = $letter + ':\'
        Write-Host ("正在搜索 {0} ..." -f $root) -ForegroundColor Gray
        $found += @(Get-ChildItem -LiteralPath $root -Filter $PluginName -File -Recurse -ErrorAction SilentlyContinue)
    }

    return $found
}

function Get-PhotoshopInstallPath {
    $registryRoots = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )

    $apps = foreach ($root in $registryRoots) {
        Get-ItemProperty -Path $root -ErrorAction SilentlyContinue |
            Where-Object {
                $_.DisplayName -like 'Adobe Photoshop*' -and
                $_.InstallLocation -and
                (Test-Path -LiteralPath (Join-Path $_.InstallLocation.Trim() 'Photoshop.exe') -PathType Leaf)
            }
    }

    $paths = @($apps | ForEach-Object { $_.InstallLocation.Trim() } | Select-Object -Unique)

    if ($paths.Count -eq 1) { return $paths[0] }

    if ($paths.Count -gt 1) {
        Write-Host ''
        Write-Host '发现多个 Photoshop 安装目录：' -ForegroundColor Yellow
        for ($i = 0; $i -lt $paths.Count; $i++) {
            Write-Host ("[{0}] {1}" -f ($i + 1), $paths[$i])
        }

        while ($true) {
            $answer = Read-Host '请输入序号，或直接输入 Photoshop 安装目录（Q 取消）'
            if ($answer -match '^(q|Q)$') { return $null }

            $number = 0
            if ([int]::TryParse($answer, [ref]$number) -and $number -ge 1 -and $number -le $paths.Count) {
                return $paths[$number - 1]
            }

            $manual = $answer.Trim().Trim('"')
            if (Test-Path -LiteralPath (Join-Path $manual 'Photoshop.exe') -PathType Leaf) { return $manual }
            Write-Host '输入无效，请重试。' -ForegroundColor Yellow
        }
    }

    if (Test-Path -LiteralPath (Join-Path $FallbackPhotoshop 'Photoshop.exe') -PathType Leaf) {
        return $FallbackPhotoshop
    }

    while ($true) {
        $manual = (Read-Host '未能自动识别 Photoshop。请输入安装目录（输入 Q 取消）').Trim().Trim('"')
        if ($manual -match '^(q|Q)$') { return $null }
        if (Test-Path -LiteralPath (Join-Path $manual 'Photoshop.exe') -PathType Leaf) { return $manual }
        Write-Host '该目录中没有找到 Photoshop.exe，请检查路径。' -ForegroundColor Yellow
    }
}

function Get-BackupPath([string]$TargetFile) {
    $simpleBackup = $TargetFile + '.bak'
    if (-not (Test-Path -LiteralPath $simpleBackup)) { return $simpleBackup }

    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $candidate = "$TargetFile`_$stamp.bak"
    $suffix = 1
    while (Test-Path -LiteralPath $candidate) {
        $candidate = "$TargetFile`_$stamp-$suffix.bak"
        $suffix++
    }
    return $candidate
}

function Invoke-Deployment {
    Clear-Host
    Write-Section 'Photoshop ICO 插件部署工具'
    Write-Host '本工具只复制插件，原始来源文件始终保留。'
    Write-Host ''

    $plugin = $null

    if (Test-Path -LiteralPath $BundledPlugin -PathType Leaf) {
        $plugin = Get-Item -LiteralPath $BundledPlugin -ErrorAction Stop
        Write-Host "已找到随包插件：$($plugin.FullName)" -ForegroundColor Green
        Write-Host '将自动使用该文件，无需手动选择。'
    }
    else {
        Write-Host '未找到随包插件，请指定其他 ICO64.8BI 文件位置。' -ForegroundColor Yellow
        Write-Host ''
        Write-Host '输入 Y：自动搜索本机所有固定磁盘'
        Write-Host '输入盘符 C D E F G H：只搜索对应磁盘（可连续输入，如 CDE）'
        Write-Host '输入路径：指定插件文件或所在文件夹'
        $choice = (Read-Host '请输入 Y、磁盘盘符或插件路径').Trim().Trim('"')

        if ($choice -match '^(?i:y)$') {
            Write-Section '自动搜索所有本机固定磁盘'
            $letters = @(Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' |
                ForEach-Object { $_.DeviceID.Substring(0, 1) })
            $found = @(Search-DriveLetters -Letters $letters)
            $plugin = Select-Plugin -Files $found
        }
        elseif ($choice -match '^[c-h](?:[\s,;，、]*[c-h])*$') {
            Write-Section '搜索指定磁盘'
            $letters = @([regex]::Matches($choice.ToUpper(), '[C-H]') | ForEach-Object { $_.Value })
            $found = @(Search-DriveLetters -Letters $letters)
            $plugin = Select-Plugin -Files $found
        }
        else {
            Write-Section '检查指定位置'
            $found = @(Find-PluginFiles -Root $choice)
            $plugin = Select-Plugin -Files $found
        }
    }

    if ($null -eq $plugin) {
        throw '没有选定插件文件，操作已取消或未找到文件。'
    }

    Write-Section '验证插件文件'
    $sourcePath = $plugin.FullName
    $sourceMD5 = (Get-FileHash -LiteralPath $sourcePath -Algorithm MD5).Hash
    Write-Host "来源文件：$sourcePath"
    Write-Host "MD5：$sourceMD5"

    if ($sourceMD5 -ne $ExpectedMD5) {
        throw 'MD5 不匹配。为避免复制错误文件，已停止操作。'
    }
    Write-Host 'MD5 验证通过。' -ForegroundColor Green

    Write-Section '识别 Photoshop 安装目录'
    $photoshopPath = Get-PhotoshopInstallPath
    if (-not $photoshopPath) { throw '未能确定 Photoshop 安装目录。' }

    $targetDirectory = Join-Path $photoshopPath 'Plug-ins\File Formats'
    $targetFile = Join-Path $targetDirectory $PluginName

    Write-Section '复制前确认'
    Write-Host "来源文件：$sourcePath"
    Write-Host "目标文件：$targetFile"

    if ([string]::Equals($sourcePath, $targetFile, [System.StringComparison]::OrdinalIgnoreCase)) {
        Write-Host '所选插件已经位于目标目录，无需复制。' -ForegroundColor Yellow
        return
    }

    $backupPath = $null
    if (Test-Path -LiteralPath $targetFile -PathType Leaf) {
        Write-Host ''
        Write-Host '目标位置已经存在 ICO64.8BI。' -ForegroundColor Yellow
        Write-Host "现有文件：$targetFile"
        $overwrite = Read-Host '是否覆盖？输入 Y 覆盖，输入 N 取消'
        if ($overwrite -notmatch '^(?i:y)$') {
            Write-Host '已取消，现有文件未更改。' -ForegroundColor Yellow
            return
        }
        $backupPath = Get-BackupPath -TargetFile $targetFile
    }

    Write-Host ''
    $confirm = Read-Host '确认开始复制请输入 Y，输入 N 取消'
    if ($confirm -notmatch '^(?i:y)$') {
        Write-Host '已取消，未进行复制。' -ForegroundColor Yellow
        return
    }

    if (-not (Test-Path -LiteralPath $targetDirectory -PathType Container)) {
        New-Item -ItemType Directory -Path $targetDirectory -Force | Out-Null
    }

    if ($backupPath) {
        Move-Item -LiteralPath $targetFile -Destination $backupPath -ErrorAction Stop
        Write-Host "原文件已备份到：$backupPath" -ForegroundColor Yellow
    }

    try {
        Copy-Item -LiteralPath $sourcePath -Destination $targetFile -ErrorAction Stop
        $copiedMD5 = (Get-FileHash -LiteralPath $targetFile -Algorithm MD5).Hash

        if ($copiedMD5 -ne $ExpectedMD5) {
            throw '复制后的 MD5 校验失败。'
        }
    }
    catch {
        Remove-Item -LiteralPath $targetFile -Force -ErrorAction SilentlyContinue

        if ($backupPath -and (Test-Path -LiteralPath $backupPath -PathType Leaf)) {
            try {
                Move-Item -LiteralPath $backupPath -Destination $targetFile -ErrorAction Stop
                Write-Host '已恢复原有目标文件。' -ForegroundColor Green
            }
            catch {
                Write-Host "警告：自动恢复失败。原文件备份仍在：$backupPath" -ForegroundColor Red
            }
        }
        throw
    }

    Write-Section '部署完成'
    Write-Host 'ICO 插件已成功复制并通过 MD5 校验。' -ForegroundColor Green
    Write-Host "安装位置：$targetFile"
    Write-Host '原始来源文件已保留。'
    if ($backupPath) {
        Write-Host "覆盖前的旧插件备份：$backupPath"
    }
}

try {
    Invoke-Deployment
}
catch {
    Write-Host ''
    Write-Host ('操作未完成：' + $_.Exception.Message) -ForegroundColor Red
}

Write-Host ''
Read-Host '按 Enter 键关闭脚本'
