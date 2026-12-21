# Dalin x Streak merge - idempotent apply script (run from project root C:\dalin)
$ErrorActionPreference = "Stop"
$pub = Get-Content pubspec.yaml -Raw
$deps = @{ 

}
foreach ($name in $deps.Keys) {
  if ($pub -notmatch "(?m)^  $([regex]::Escape($name))\s*:") {
    $pub = $pub -replace "(?m)^(dependencies:\s*\r?\n)", "`$1  $name`: $($deps[$name])`r`n"
    Write-Host "added dependency $name $($deps[$name])"
  } else { Write-Host "dependency $name already present (kept as-is)" }
}
Set-Content pubspec.yaml $pub -NoNewline
$manifestPath = "android\app\src\main\AndroidManifest.xml"
$manifest = Get-Content $manifestPath -Raw
$perms = @(

)
foreach ($perm in $perms) {
  if ($manifest -notmatch [regex]::Escape($perm)) {
    $manifest = $manifest -replace "</manifest>", "    <uses-permission android:name=`"$perm`"/>`r`n</manifest>"
    Write-Host "added permission $perm"
  }
}
Set-Content $manifestPath $manifest -NoNewline
Write-Host "Phase 9 is documentation/closure only. Review docs/streak-merge/PLAY-CLOSURE.md"
Write-Host "apply script done"
