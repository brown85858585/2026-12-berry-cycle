# make_transparent.ps1
# Убирает розовый фон у спрайт-листа заливкой от краёв картинки.
# Заливка идёт от границ, поэтому ботов внутри листа (включая розового
# в нижнем ряду) она не трогает — их защищает тёмный контур.
# Использование: make_transparent.bat  или
#   powershell -File make_transparent.ps1 -Path "путь\к\картинке.png" -Tolerance 40

param(
    [string]$Path = ".\assets\Gum Bot sprites.png",
    [int]$Tolerance = 40,
    [string]$OutFile = ""
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

if (-not (Test-Path -LiteralPath $Path)) {
    Write-Host "Файл не найден: $Path" -ForegroundColor Red
    exit 1
}

# Бэкап оригинала (один раз)
$backup = [System.IO.Path]::ChangeExtension($Path, ".original.png")
if (-not (Test-Path -LiteralPath $backup)) {
    Copy-Item -LiteralPath $Path -Destination $backup
    Write-Host "Бэкап: $backup"
}

$bmp = [System.Drawing.Bitmap]::new($Path)
$w = $bmp.Width; $h = $bmp.Height
Write-Host ("Размер: {0}x{1}" -f $w, $h)

$rect = New-Object System.Drawing.Rectangle(0, 0, $w, $h)
$data = $bmp.LockBits($rect, [System.Drawing.Imaging.ImageLockMode]::ReadWrite,
                      [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$bytes = New-Object byte[] ($w * $h * 4)
[System.Runtime.InteropServices.Marshal]::Copy($data.Scan0, $bytes, 0, $bytes.Length)

# Цвет фона берём из угла (0,0)
$bgR = $bytes[2]; $bgG = $bytes[1]; $bgB = $bytes[0]
Write-Host ("Цвет фона: R={0} G={1} B={2}" -f $bgR, $bgG, $bgB)

$visited = New-Object bool[] ($w * $h)
$stack = New-Object 'System.Collections.Generic.Stack[int]'

for ($x = 0; $x -lt $w; $x++) {
    $stack.Push($x)
    $stack.Push($x + ($h - 1) * $w)
}
for ($y = 0; $y -lt $h; $y++) {
    $stack.Push($y * $w)
    $stack.Push(($w - 1) + $y * $w)
}

$count = 0
while ($stack.Count -gt 0) {
    $p = $stack.Pop()
    if ($visited[$p]) { continue }
    $visited[$p] = $true
    $i = $p * 4
    $dr = $bytes[$i + 2] - $bgR; if ($dr -lt 0) { $dr = -$dr }
    $dg = $bytes[$i + 1] - $bgG; if ($dg -lt 0) { $dg = -$dg }
    $db = $bytes[$i] - $bgB;     if ($db -lt 0) { $db = -$db }
    if ($dr -le $Tolerance -and $dg -le $Tolerance -and $db -le $Tolerance) {
        $bytes[$i + 3] = 0
        $count++
        $x = $p % $w; $y = [math]::Floor($p / $w)
        if ($x -gt 0)     { $stack.Push($p - 1) }
        if ($x -lt $w - 1) { $stack.Push($p + 1) }
        if ($y -gt 0)     { $stack.Push($p - $w) }
        if ($y -lt $h - 1) { $stack.Push($p + $w) }
    }
}

[System.Runtime.InteropServices.Marshal]::Copy($bytes, 0, $data.Scan0, $bytes.Length)
$bmp.UnlockBits($data)

if ($OutFile -eq "") { $OutFile = $Path }
$tmp = "$OutFile.tmp"
$bmp.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
Move-Item -LiteralPath $tmp -Destination $OutFile -Force

Write-Host ("Сделано прозрачных пикселей: {0} из {1}" -f $count, ($w * $h)) -ForegroundColor Green
if ($count -eq 0) {
    Write-Host "Ни один пиксель не совпал с фоном. Попробуйте увеличить -Tolerance (например 60)." -ForegroundColor Yellow
}
