# エラー音の候補を生成する（すべてスクリプト生成＝権利関係の心配なし）
param([string]$OutDir)

$rate = 44100

function New-Buffer { New-Object System.Collections.Generic.List[double] }

function Add-Silence($buf, $ms) {
    $n = [int]($rate * $ms / 1000)
    for ($i = 0; $i -lt $n; $i++) { $buf.Add(0.0) }
}

# $shape: 'sine' = 純音（やわらかい） / 'buzz' = 倍音入り（硬い）
# $toFreq を指定すると周波数が滑らかに下降する
function Add-Tone($buf, $freq, $ms, $vol, $shape = 'sine', $toFreq = 0) {
    $n = [int]($rate * $ms / 1000)
    $fade = [int]($rate * 0.012)          # 12ms のフェードでプチノイズを防ぐ
    $phase = 0.0
    for ($i = 0; $i -lt $n; $i++) {
        $p = $i / [double]$n
        $f = if ($toFreq -gt 0) { $freq + ($toFreq - $freq) * $p } else { $freq }
        $phase += 2 * [math]::PI * $f / $rate
        $v = [math]::Sin($phase)
        if ($shape -eq 'buzz') {
            $v = ($v + 0.35 * [math]::Sin($phase * 2) + 0.15 * [math]::Sin($phase * 3)) / 1.5
        }
        # 立ち上がり/立ち下がりのフェード＋全体を緩やかに減衰
        $env = [math]::Min(1.0, [math]::Min($i / [double]$fade, ($n - $i) / [double]$fade))
        $env *= (1.0 - 0.35 * $p)
        $buf.Add($v * $vol * $env)
    }
}

function Save-Wav($buf, $path) {
    $ms = New-Object IO.MemoryStream
    $w = New-Object IO.BinaryWriter($ms)
    $data = $buf.Count * 2
    $w.Write([Text.Encoding]::ASCII.GetBytes("RIFF")); $w.Write([int](36 + $data))
    $w.Write([Text.Encoding]::ASCII.GetBytes("WAVEfmt ")); $w.Write([int]16)
    $w.Write([int16]1); $w.Write([int16]1); $w.Write([int]$rate)
    $w.Write([int]($rate * 2)); $w.Write([int16]2); $w.Write([int16]16)
    $w.Write([Text.Encoding]::ASCII.GetBytes("data")); $w.Write([int]$data)
    foreach ($s in $buf) {
        $v = [math]::Max(-1.0, [math]::Min(1.0, $s))
        $w.Write([int16]([math]::Round($v * 32767)))
    }
    $w.Flush()
    [IO.File]::WriteAllBytes($path, $ms.ToArray())
    $w.Dispose(); $ms.Dispose()
}

# A: 下降する2音（やわらかい「ピンポン」系。失敗を知らせる定番の形）
$a = New-Buffer
Add-Tone $a 784 130 0.5 'sine'      # G5
Add-Silence $a 30
Add-Tone $a 523 260 0.5 'sine'      # C5
Add-Silence $a 60
Save-Wav $a (Join-Path $OutDir "error_A_soft.wav")

# B: 低めのブザー2回（はっきり「エラー」と分かる硬い音）
$b = New-Buffer
Add-Tone $b 311 110 0.45 'buzz'     # D#4
Add-Silence $b 70
Add-Tone $b 311 190 0.45 'buzz'
Add-Silence $b 60
Save-Wav $b (Join-Path $OutDir "error_B_buzz.wav")

# C: 短く滑り落ちる1音（主張が控えめ。ゲーム中でも邪魔になりにくい）
$c = New-Buffer
Add-Tone $c 660 240 0.5 'sine' 330
Add-Silence $c 60
Save-Wav $c (Join-Path $OutDir "error_C_drop.wav")

Get-ChildItem $OutDir -Filter "error_*.wav" | Select-Object Name, Length
