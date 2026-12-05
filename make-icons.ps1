# Génère les icônes PNG de la version web à partir du dessin de l'icône Android (viewport 108x108).
Add-Type -AssemblyName System.Drawing
$out = Join-Path $PSScriptRoot "icons"
New-Item -ItemType Directory -Force $out | Out-Null

function New-Icon([int]$size, [double]$from, [double]$span, [string]$file) {
    $bmp = New-Object System.Drawing.Bitmap $size, $size
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.Clear([System.Drawing.Color]::FromArgb(255, 7, 11, 26))
    $k = $size / $span
    $P = { param($v) ($v - $from) * $k }

    $ring = {
        param($r, $w, $a)
        $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb($a, 255, 255, 255)), ([float]($w * $k))
        $x = & $P (54 - $r)
        $g.DrawEllipse($pen, [float]$x, [float]$x, [float](2 * $r * $k), [float](2 * $r * $k))
        $pen.Dispose()
    }
    $disc = {
        param($cx, $cy, $r, $color)
        $b = New-Object System.Drawing.SolidBrush $color
        $g.FillEllipse($b, [float](& $P ($cx - $r)), [float](& $P ($cy - $r)), [float](2 * $r * $k), [float](2 * $r * $k))
        $b.Dispose()
    }

    & $ring 30 1.6 0x66
    & $ring 19 1.4 0x44
    & $disc 54 54 9 ([System.Drawing.Color]::FromArgb(255, 0xFF, 0xB3, 0x00))
    & $disc 54 54 5 ([System.Drawing.Color]::FromArgb(255, 0xFF, 0xF3, 0xB0))
    & $disc 38 63.5 3.5 ([System.Drawing.Color]::FromArgb(255, 0xFF, 0x3D, 0x6E))
    & $disc 75.2 32.8 5 ([System.Drawing.Color]::FromArgb(255, 0x4D, 0xE8, 0xFF))

    $g.Dispose()
    $bmp.Save((Join-Path $out $file), [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
}

# Icônes « normales » : on recadre un peu pour que le dessin remplisse mieux l'icône.
New-Icon 180 14 80 "apple-touch-icon.png"
New-Icon 192 14 80 "icon-192.png"
New-Icon 512 14 80 "icon-512.png"
# Icône « maskable » (Android) : dessin complet avec la marge de sécurité.
New-Icon 512 0 108 "icon-maskable-512.png"
Write-Output "Icônes créées dans $out"
