<#
RobloxGit setup — ติดตั้งทุกอย่างและเริ่ม sync ในคำสั่งเดียว

  .\setup.ps1 -Repo https://github.com/<owner>/<repo>.git   # clone โปรเจกต์ทีม แล้ว sync
  .\setup.ps1                                               # ใช้โปรเจกต์ในโฟลเดอร์ปัจจุบัน
  .\setup.ps1 -Path C:\work\game                            # ใช้โปรเจกต์ที่อยู่ในเครื่องแล้ว
  .\setup.ps1 -NoServe                                      # ติดตั้งอย่างเดียว ไม่เริ่ม sync
  .\setup.ps1 -SkipPlugin                                   # มี Argon plugin จาก Creator Store แล้ว

รันซ้ำได้ทุกครั้ง: อะไรที่ติดตั้งแล้วจะข้าม และจะ pull โค้ดล่าสุดก่อนเริ่ม sync
#>
param(
    [string]$Repo,
    [string]$Path,
    [int]$Port = 8000,
    [switch]$NoServe,
    [switch]$SkipPlugin   # ใช้ถ้าติดตั้ง Argon จาก Creator Store แล้ว (กัน plugin ซ้ำ 2 ตัว)
)

$ErrorActionPreference = 'Stop'

function Write-Step($msg) { Write-Host "`n==> $msg" -ForegroundColor Cyan }
function Write-Ok($msg)   { Write-Host "    OK  $msg" -ForegroundColor Green }
function Write-Skip($msg) { Write-Host "    --  $msg" -ForegroundColor DarkGray }
function Test-Cmd($name)  { [bool](Get-Command $name -ErrorAction SilentlyContinue) }
function Update-SessionPath {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
                [Environment]::GetEnvironmentVariable('Path', 'User') + ';' +
                "$HOME\.rokit\bin"
}
function Invoke-Native {
    # รันโปรแกรมภายนอก แล้วหยุดถ้า exit code ไม่ใช่ 0
    $exe, $rest = $args
    & $exe @rest
    if ($LASTEXITCODE -ne 0) { throw "'$exe $($rest -join ' ')' failed (exit $LASTEXITCODE)" }
}

Update-SessionPath

# 1. Git ---------------------------------------------------------------
Write-Step 'Git'
if (Test-Cmd git) {
    Write-Skip "ติดตั้งแล้ว ($(git --version))"
} else {
    if (-not (Test-Cmd winget)) { throw 'ไม่พบ git และ winget — ติดตั้ง Git จาก https://git-scm.com แล้วรันใหม่' }
    Invoke-Native winget install --id Git.Git -e --source winget
    Update-SessionPath
    Write-Ok 'ติดตั้ง Git แล้ว'
}

# 2. Rokit -------------------------------------------------------------
Write-Step 'Rokit (ตัวจัดการ tool ของ Roblox)'
if (Test-Cmd rokit) {
    Write-Skip 'ติดตั้งแล้ว'
} else {
    $release = Invoke-RestMethod 'https://api.github.com/repos/rojo-rbx/rokit/releases/latest' -Headers @{ 'User-Agent' = 'robloxgit-setup' }
    $asset = $release.assets | Where-Object { $_.name -match 'windows-x86_64\.zip$' } | Select-Object -First 1
    if (-not $asset) { throw 'หาไฟล์ Rokit สำหรับ Windows ใน release ล่าสุดไม่เจอ' }
    $tmp = Join-Path $env:TEMP "rokit-$([guid]::NewGuid())"
    New-Item -ItemType Directory $tmp | Out-Null
    $zip = Join-Path $tmp $asset.name
    Invoke-WebRequest $asset.browser_download_url -OutFile $zip
    Expand-Archive $zip -DestinationPath $tmp
    Invoke-Native (Join-Path $tmp 'rokit.exe') self-install
    Remove-Item -Recurse -Force $tmp
    Update-SessionPath
    Write-Ok "ติดตั้ง Rokit $($release.tag_name) แล้ว"
}

# 3. Argon CLI ---------------------------------------------------------
Write-Step 'Argon CLI'
if (Test-Cmd argon) {
    Write-Skip "ติดตั้งแล้ว ($(argon --version))"
} else {
    Invoke-Native rokit trust argon-rbx/argon
    Invoke-Native rokit add argon-rbx/argon --global
    Update-SessionPath
    Write-Ok "ติดตั้ง $(argon --version) แล้ว"
}

# 4. Studio plugin -----------------------------------------------------
Write-Step 'Argon plugin สำหรับ Roblox Studio'
if ($SkipPlugin) {
    Write-Skip 'ข้าม (-SkipPlugin)'
} else {
    & argon plugin install -y
    if ($LASTEXITCODE -ne 0) {
        # argon หา Studio ไม่เจอในบางเครื่อง → ติดตั้งลงโฟลเดอร์ Plugins ของ Studio ตรง ๆ
        $pluginDir = Join-Path $env:LOCALAPPDATA 'Roblox\Plugins'
        New-Item -ItemType Directory -Force $pluginDir | Out-Null
        Invoke-Native argon plugin install (Join-Path $pluginDir 'Argon.rbxm') -y
    }
    Write-Ok 'ติดตั้ง/อัปเดต plugin แล้ว (ถ้า Studio เปิดอยู่ ให้ปิดแล้วเปิดใหม่)'
}

# 5. VS Code extension -------------------------------------------------
Write-Step 'VS Code extension'
if (-not (Test-Cmd code)) {
    Write-Skip 'ไม่พบ VS Code — ข้าม (builder ไม่ต้องใช้)'
} elseif ((code --list-extensions) -contains 'dervex.argon') {
    Write-Skip 'ติดตั้งแล้ว'
} else {
    Invoke-Native code --install-extension dervex.argon
    Write-Ok 'ติดตั้ง dervex.argon แล้ว'
}

# 6. Project -----------------------------------------------------------
Write-Step 'โปรเจกต์'
if ($Repo) {
    if (-not $Path) { $Path = Join-Path (Get-Location) ([IO.Path]::GetFileNameWithoutExtension($Repo.TrimEnd('/'))) }
    if (Test-Path (Join-Path $Path '.git')) {
        Write-Skip "มีอยู่แล้วที่ $Path"
    } else {
        Invoke-Native git clone $Repo $Path
        Write-Ok "clone ไว้ที่ $Path"
    }
}
if (-not $Path) { $Path = (Get-Location).Path }
$Path = (Resolve-Path $Path).Path
if (-not (Test-Path (Join-Path $Path 'default.project.json'))) {
    throw "ไม่พบ default.project.json ใน $Path — ใส่ -Repo หรือ -Path ให้ชี้ไปที่โปรเจกต์"
}

$attr = Join-Path $Path '.gitattributes'
if (-not (Test-Path $attr)) {
    Set-Content $attr "* text=auto eol=lf`n*.rbxm binary`n*.rbxl binary" -Encoding ascii
    Write-Ok 'สร้าง .gitattributes (กัน line ending เพี้ยน) — อย่าลืม commit'
}

Push-Location $Path
try {
    if (Test-Path .git) {
        $hasRemote = [bool](git remote)
        $dirty = [bool](git status --porcelain)
        if (-not $hasRemote) {
            Write-Skip 'ยังไม่มี remote — ข้ามการ pull'
        } elseif ($dirty) {
            Write-Host '    !!  มีไฟล์ที่ยังไม่ commit — ข้ามการ pull เพื่อไม่ให้งานหาย' -ForegroundColor Yellow
        } else {
            Invoke-Native git pull --ff-only
            Write-Ok 'pull โค้ดล่าสุดแล้ว'
        }
    }

    # 7. Sync ----------------------------------------------------------
    if ($NoServe) {
        Write-Host "`nติดตั้งเสร็จ เริ่ม sync เองได้ด้วย: argon serve  (ในโฟลเดอร์ $Path)" -ForegroundColor Green
        return
    }

    Write-Host @"

==> เริ่ม sync ที่ http://localhost:$Port

    ใน Roblox Studio (ครั้งแรกครั้งเดียว):
      1. เปิด Argon plugin > รูปเฟือง
         - Two-Way Sync         = เปิด
         - Syncback Properties  = เปิด
         - Only Code Mode       = ปิด
      2. กด Connect

    ห้ามเชื่อมกับ place เกมจริงจนกว่าจะแน่ใจว่าไฟล์ในโปรเจกต์ตรงกับของใน place
    กด Ctrl+C เพื่อหยุด sync

"@ -ForegroundColor Green
    Invoke-Native argon serve --port $Port
}
finally {
    Pop-Location
}
