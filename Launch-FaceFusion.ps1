# FaceFusion launcher - double-click desktop icon runs this
$ErrorActionPreference = 'SilentlyContinue'
$Host.UI.RawUI.WindowTitle = "FaceFusion chal raha hai - is window ko band mat karo"
$conda   = "C:\Users\ejaz\miniconda3\Scripts\conda.exe"
$appDir  = "C:\Users\ejaz\Desktop\facefusion"
$url     = "http://127.0.0.1:7860"

function Test-Port {
    $c = New-Object Net.Sockets.TcpClient
    try { $c.Connect('127.0.0.1', 7860); $true } catch { $false } finally { $c.Close() }
}

# Agar pehle se chal raha hai -> sirf browser kholo
if (Test-Port) {
    Write-Host "FaceFusion pehle se ON hai. Browser khol raha hoon..." -ForegroundColor Green
    Start-Process $url
    Start-Sleep 2
    return
}

Write-Host "FaceFusion start ho raha hai... (pehli baar thoda time lagta hai)" -ForegroundColor Cyan
Write-Host "Jab ready ho, browser khud khul jayega. Ye window band mat karna." -ForegroundColor Yellow

# Server ready hote hi browser kholne ke liye background job
Start-Job -ScriptBlock {
    function TP { $c = New-Object Net.Sockets.TcpClient; try { $c.Connect('127.0.0.1',7860); $true } catch { $false } finally { $c.Close() } }
    for ($i = 0; $i -lt 300; $i++) { if (TP) { Start-Process "http://127.0.0.1:7860"; break }; Start-Sleep 1 }
} | Out-Null

Set-Location $appDir
& $conda run -n facefusion --no-capture-output python facefusion.py run

Write-Host "FaceFusion band ho gaya. Koi bhi key dabao..." -ForegroundColor Red
$null = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')
