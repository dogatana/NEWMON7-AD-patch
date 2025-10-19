# 引数チェック
if ($args.Count -ne  2) {
  Write-Host "usage: patch.ps1 infile outfile"
  exit 1
} else {
  Write-Host "patch $($args[0]) to $($args[1])"
}
$infile = $args[0]
$outfile = $args[1]

if (!(Test-Path $infile)) {
  Write-Host "file '${infile}' not found"
  exit 1
}

# 00a9 から書き換え
$patch_ofs = 0xa9
# 書き換えデータ
$patch_data = [byte[]](
  0x18, 0x04, 0x00, 0x00, 0x18, 0xD3, 0xCA, 0x0F, 
  0x0C, 0xFE, 0x26, 0xCA, 0x0E, 0x0E, 0xFE, 0x4C, 
  0x28, 0x1E
)

# NEWMON7.ROM の読み込み
$monitor = [System.IO.File]::ReadAllBytes((Resolve-Path $infile).Path)

# サイズチェック
if ($monitor.Length -ne 4096) {
  Write-Host "file size must be 4096, but $($monitor.Length)"
  exit 1
}

# パッチ適用
[Array]::Copy($patch_data, 0, $monitor, $patch_ofs, $patch_data.Length)

# パッチ後の NEWMON7.ROM 書き出し
$outpath = Join-Path $PWD.path $outfile
[System.IO.File]::WriteAllBytes($outpath, $monitor)

