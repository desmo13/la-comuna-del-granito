param([Parameter(Mandatory=$true)][string]$Salida)
$ErrorActionPreference = 'Stop'
$destino = (Resolve-Path -LiteralPath $Salida).Path
$zip = Join-Path $destino 'La-Comuna-del-Granito-0.16.0.zip'
$exe = Join-Path $destino 'Instalar-La-Comuna-0.16.0.exe'
$csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
$refs = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319'
if (!(Test-Path -LiteralPath $zip)) {throw 'Primero genera el ZIP con preparar.py.'}
$icono = Join-Path $destino 'actas.ico'
# La insignia original es un PNG de 32 por 32. ICO permite incluirla tal cual.
$png = [IO.File]::ReadAllBytes((Join-Path $PSScriptRoot '..\arte\edificios\actas.png'))
$ico = [byte[]](0,0,1,0,1,0,32,32,0,0,1,0,32,0) + [BitConverter]::GetBytes([int]$png.Length) + [byte[]](22,0,0,0) + $png
[IO.File]::WriteAllBytes($icono,$ico)
$fuentes = (Get-ChildItem -LiteralPath $PSScriptRoot -Filter '*.cs' -File).FullName
$libs = @('System','System.Core','System.Windows.Forms','System.Drawing','System.Web.Extensions','System.IO.Compression') | ForEach-Object { "/reference:$refs\$_.dll" }
& $csc /nologo /target:winexe /platform:x64 /optimize+ /codepage:65001 /utf8output /noconfig "/out:$exe" "/win32icon:$icono" "/win32manifest:$PSScriptRoot\aplicacion.manifest" "/resource:$zip,Paquete.zip" @libs @fuentes
if ($LASTEXITCODE -ne 0) {throw 'Error de compilacion.'}
Get-FileHash -LiteralPath $zip,$exe -Algorithm SHA256 | Format-List Path,Hash
