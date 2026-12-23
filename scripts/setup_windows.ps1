# Cai Kafka 3.9.0 (che do ZooKeeper) va moi truong Python .venv cho Lab 5 tren Windows.
#   powershell -ExecutionPolicy Bypass -File scripts\setup_windows.ps1
# Chay lai an toan: buoc nao xong roi thi bo qua. Khong tu khoi dong Kafka.
# Tep nay chi dung ky tu ASCII vi Windows PowerShell 5.1 doc sai tieng Viet khong BOM.
param([string]$KafkaHome = $(if ($env:KAFKA_HOME) { $env:KAFKA_HOME } else { "C:\kafka" }))
$ErrorActionPreference = "Stop"
Set-Location (Split-Path -Parent $PSScriptRoot)

$Name = "kafka_2.13-3.9.0"
$Url = "https://archive.apache.org/dist/kafka/3.9.0/$Name.tgz"

Write-Output "[1/5] Kiem tra tai lieu lab"
foreach ($f in "data\Orders.csv", "examples\lab5lib.py", "examples\consumer_demo.py", "examples\sinklib.py",
               "src\producer_orders.py", "src\consumer_sink.py", "setup\functions.ps1",
               "setup\configure_kafka_windows.ps1", "setup\requirements-homework.txt") {
    if (-not (Test-Path $f)) { throw "Thieu $f. Giai nen bo tai lieu Lab 5 vao thu muc goc cua repo roi chay lai." }
}

Write-Output "[2/5] Kiem tra Java"
# Goi qua cmd vi java in phien ban ra stderr, PowerShell 5.1 se coi do la loi.
$javaText = (cmd /c "java -version 2>&1") -join "`n"
if ($javaText -notmatch 'version "(\d+)') { throw "Chua co Java. Cai JDK 17: winget install EclipseAdoptium.Temurin.17.JDK roi mo cua so moi." }
$javaMajor = [int]$Matches[1]
if ($javaMajor -lt 11 -or $javaMajor -gt 23) { throw "Can Java 11 den 23 (nen dung 17), may dang dung $javaMajor." }

Write-Output "[3/5] Kafka o $KafkaHome"
if (-not (Test-Path "$KafkaHome\bin\windows\kafka-server-start.bat")) {
    if (Test-Path $KafkaHome) { throw "$KafkaHome da ton tai nhung khong phai Kafka. Doi ten thu muc do roi chay lai." }
    # May chu luu tru cua Apache co luc rat cham. File tai do nam trong $tmp, chay lai se tai tiep.
    $tmp = "$KafkaHome-tmp"
    $curl = "$env:SystemRoot\System32\curl.exe"
    New-Item -ItemType Directory -Force $tmp | Out-Null
    Write-Output "  Tai Kafka (khoang 120 MB, co the mat 5 den 20 phut)"
    & $curl -fsSL --retry 5 -o "$tmp\sha512.txt" "$Url.sha512"
    if ($LASTEXITCODE -ne 0) { throw "Khong tai duoc ma SHA512. Kiem tra mang roi chay lai." }
    if (-not (Test-Path "$tmp\$Name.tgz")) {
        & $curl -fL --retry 5 -C - -sS -o "$tmp\$Name.tgz.part" $Url
        if ($LASTEXITCODE -ne 0) { throw "Tai Kafka bi gian doan. Chay lai de tai tiep." }
        Move-Item "$tmp\$Name.tgz.part" "$tmp\$Name.tgz"
    }
    $want = ((Get-Content -Raw "$tmp\sha512.txt") -replace '(?s)^.*:', '') -replace '\s', ''
    $got = (Get-FileHash -Algorithm SHA512 "$tmp\$Name.tgz").Hash
    if ($want -ne $got) {
        Remove-Item "$tmp\$Name.tgz"
        throw "File Kafka tai ve sai SHA512, da xoa. Hay chay lai."
    }
    # Dung tar cua Windows, tranh tar cua Git Bash hieu nham o dia C:
    & "$env:SystemRoot\System32\tar.exe" -xzf "$tmp\$Name.tgz" -C $tmp
    if ($LASTEXITCODE -ne 0) { throw "Khong giai nen duoc Kafka." }
    Move-Item "$tmp\$Name" $KafkaHome
    Remove-Item -Recurse -Force $tmp
}

Write-Output "[4/5] Cau hinh Kafka"
& ".\setup\configure_kafka_windows.ps1" -KafkaHome $KafkaHome

Write-Output "[5/5] Python .venv"
$venvPython = ".venv\Scripts\python.exe"
if (-not (Test-Path $venvPython)) {
    $py = $null
    foreach ($c in "py -3.11", "py -3.12", "py -3.13", "py -3.10", "python") {
        $text = (cmd /c "$c --version 2>&1") -join " "
        if ($LASTEXITCODE -eq 0 -and $text -match 'Python 3\.(10|11|12|13)\.') { $py = $c; break }
    }
    if (-not $py) { throw "Can Python 3.10 den 3.13. Cai: winget install Python.Python.3.11 roi mo cua so moi." }
    cmd /c "$py -m venv .venv"
    if ($LASTEXITCODE -ne 0) { throw "Khong tao duoc .venv." }
}
& $venvPython -m pip install -q -r setup\requirements-homework.txt
if ($LASTEXITCODE -ne 0) { throw "Cai thu vien Python that bai." }
& $venvPython -c "import kafka, pyarrow; print('kafka-python', kafka.__version__, '| pyarrow', pyarrow.__version__)"
if ($LASTEXITCODE -ne 0) { throw "Khong nap duoc thu vien Python." }
Write-Output "XONG. Buoc tiep theo: mo ZooKeeper va Kafka theo workflow/1-cai-dat.md"
