<#
.SYNOPSIS
  Menjalankan simulasi CloudSim ABC dan Cuckoo Search (Kelompok 5 SOKA).

.EXAMPLE
  .\run-metaheuristik.ps1                       # eksperimen lengkap 100-1000 task -> folder results
  .\run-metaheuristik.ps1 -StartTasks 100 -EndTasks 300 -OutputDirectory results-uji
  .\run-metaheuristik.ps1 -Demo 10              # demo singkat 10 task, tidak menulis CSV
#>
param(
    [ValidateRange(100,1000)][int]$StartTasks = 100,
    [ValidateRange(100,1000)][int]$EndTasks = 1000,
    [string]$OutputDirectory = 'results',
    [ValidateRange(0,20)][int]$Demo = 0
)
$ErrorActionPreference = 'Stop'

# Cari JDK dan Maven: pakai folder .tools di folder induk bila ada, jika tidak pakai PATH.
$toolRoot = Join-Path (Split-Path $PSScriptRoot -Parent) '.tools'
$localJdk = Join-Path $toolRoot 'jdk-21.0.12.1+1'
$localMvn = Join-Path $toolRoot 'apache-maven-3.9.9/bin/mvn.cmd'
$localM2  = Join-Path $toolRoot 'm2'
$mvnArgs = @()
if ((Test-Path $localMvn) -and (Test-Path $localJdk)) {
    $env:JAVA_HOME = $localJdk
    $env:Path = "$localJdk\bin;$env:Path"
    $mvn = $localMvn
    if (Test-Path $localM2) { $mvnArgs += "-Dmaven.repo.local=$localM2" }
} elseif (Get-Command mvn -ErrorAction SilentlyContinue) {
    $mvn = 'mvn'
} else {
    throw 'Maven tidak ditemukan. Instal JDK 17+ dan Maven 3.9+, lalu pastikan "mvn" ada di PATH.'
}

$programArgs = if ($Demo -gt 0) { "$Demo" } else { "--range $StartTasks $EndTasks $OutputDirectory" }
# Profil host heterogen (2 Host A 1000 MIPS + 2 Host B 2000 MIPS) diaktifkan lewat system property.
$mvnArgs += @('-q', 'compile', 'exec:java', '-Dsoka.infrastructure.image=true',
              '-Dexec.mainClass=soka.Main', "-Dexec.args=$programArgs")

Push-Location $PSScriptRoot
try {
    & $mvn @mvnArgs
    if ($LASTEXITCODE -ne 0) { throw 'Eksekusi gagal. Periksa pesan di atas.' }
} finally {
    Pop-Location
}
