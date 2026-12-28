param(
    [string]$RepoRoot = (Split-Path -Parent $PSScriptRoot),
    [string]$HappyBuddyRef = "C:\Users\elvis\Documents\GitHub\happy-buddy",
    [string]$CcGameRef = "C:\Users\elvis\Documents\GitHub\ccgame"
)

$ErrorActionPreference = "Stop"
$script:Failures = New-Object System.Collections.Generic.List[string]
$script:Checks = 0

function Assert-True {
    param([bool]$Condition, [string]$Message)
    $script:Checks++
    if (-not $Condition) {
        $script:Failures.Add($Message)
        Write-Host "[FAIL] $Message" -ForegroundColor Red
    }
    return $Condition
}

function Get-FreeTcpPort {
    $listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, 0)
    $listener.Start()
    $port = ([System.Net.IPEndPoint]$listener.LocalEndpoint).Port
    $listener.Stop()
    return $port
}

Write-Host "=== 1. Checking docs/ export invariants ==="
$docsDir = Join-Path $RepoRoot "docs"
$webBridge = Join-Path $RepoRoot "web\hb-bridge.js"
$docsBridge = Join-Path $docsDir "hb-bridge.js"

$requiredFiles = @(
    (Join-Path $docsDir "index.html"),
    (Join-Path $docsDir ".nojekyll"),
    (Join-Path $docsDir ".gdignore"),
    $docsBridge,
    (Join-Path $docsDir "apple-touch-icon.png")
)
foreach ($rf in $requiredFiles) {
    Assert-True (Test-Path -LiteralPath $rf) "Missing required docs file: $rf" | Out-Null
}

if ((Test-Path -LiteralPath $webBridge) -and (Test-Path -LiteralPath $docsBridge)) {
    $h1 = (Get-FileHash -LiteralPath $webBridge -Algorithm SHA256).Hash
    $h2 = (Get-FileHash -LiteralPath $docsBridge -Algorithm SHA256).Hash
    Assert-True ($h1 -eq $h2) "docs/hb-bridge.js is out of sync with web/hb-bridge.js" | Out-Null
}

if (Test-Path -LiteralPath $docsDir) {
    $importFiles = Get-ChildItem -LiteralPath $docsDir -Recurse -File -Filter "*.import" -ErrorAction SilentlyContinue
    Assert-True (($importFiles | Measure-Object).Count -eq 0) "Found stray .import files under docs/: $(($importFiles | ForEach-Object { $_.FullName }) -join ', ')" | Out-Null

    $maxBytes = 100MB
    $allDocsFiles = Get-ChildItem -LiteralPath $docsDir -Recurse -File -Force
    foreach ($df in $allDocsFiles) {
        Assert-True ($df.Length -lt $maxBytes) "File exceeds 100 MB limit: $($df.FullName) ($([math]::Round($df.Length / 1MB, 2)) MB)" | Out-Null
    }
    $pckFile = Join-Path $docsDir "index.pck"
    if (Test-Path -LiteralPath $pckFile) {
        $pckMb = [math]::Round((Get-Item -LiteralPath $pckFile).Length / 1MB, 2)
        Write-Host "  docs/index.pck size: $pckMb MB"
        Assert-True ($pckMb -lt 5.0) "docs/index.pck regression: expected < 5.0 MB after optimization, got $pckMb MB" | Out-Null
    }

    $musicDir = Join-Path $docsDir "assets\music"
    $unlockMusicDir = Join-Path $docsDir "assets\unlock-music"
    $musicCount = if (Test-Path -LiteralPath $musicDir) { (Get-ChildItem -LiteralPath $musicDir -File -Filter "*.mp3").Count } else { 0 }
    $unlockCount = if (Test-Path -LiteralPath $unlockMusicDir) { (Get-ChildItem -LiteralPath $unlockMusicDir -File -Filter "*.mp3").Count } else { 0 }
    Assert-True ($musicCount -eq 6) "Expected 6 MP3s in docs/assets/music, found $musicCount" | Out-Null
    Assert-True ($unlockCount -eq 8) "Expected 8 MP3s in docs/assets/unlock-music, found $unlockCount" | Out-Null

    $voicesEnDir = Join-Path $docsDir "assets\voices\en"
    $voicesManifest = Join-Path $voicesEnDir "manifest.json"
    Assert-True (Test-Path -LiteralPath $voicesManifest) "Missing studio voice pack manifest: $voicesManifest" | Out-Null
    $voiceMp3Count = if (Test-Path -LiteralPath $voicesEnDir) { (Get-ChildItem -LiteralPath $voicesEnDir -Recurse -File -Filter "*.mp3").Count } else { 0 }
    Write-Host "  docs/assets/voices/en MP3 clips: $voiceMp3Count"
    Assert-True ($voiceMp3Count -ge 1800) "Expected >= 1800 studio English female MP3 clips in docs/assets/voices/en, found $voiceMp3Count" | Out-Null
}

Write-Host "=== 2. Checking reference repo cleanliness ==="
foreach ($refPath in @($HappyBuddyRef, $CcGameRef)) {
    if ((Test-Path -LiteralPath $refPath) -and (Test-Path -LiteralPath (Join-Path $refPath ".git"))) {
        $gitOut = & git -C $refPath status --short 2>&1
        $clean = [string]::IsNullOrWhiteSpace(($gitOut -join "`n"))
        Assert-True $clean "Reference repo not clean ($refPath): $($gitOut -join '; ')" | Out-Null
    }
}

Write-Host "=== 3. Starting local HTTP server + headless browser CDP smoke test ==="
$browserPath = $null
foreach ($cand in @(
    "C:\Program Files\Google\Chrome\Application\chrome.exe",
    "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
)) {
    if (Test-Path -LiteralPath $cand) {
        $browserPath = $cand
        break
    }
}

if (-not (Assert-True ($null -ne $browserPath) "Neither Chrome nor Edge found for web smoke test")) {
    Write-Host "=== verify_web summary: $($script:Checks) checks, $($script:Failures.Count) failures ===" -ForegroundColor Red
    exit 1
}

$httpPort = Get-FreeTcpPort
$cdpPort = Get-FreeTcpPort
$tempProfile = Join-Path $env:TEMP ("hb_cdp_" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tempProfile -Force | Out-Null

$sharedState = [hashtable]::Synchronized(@{
    Stop = $false
    DocsDir = (Resolve-Path -LiteralPath $docsDir).Path
    ServerError = ""
})

$runspace = [System.Management.Automation.Runspaces.RunspaceFactory]::CreateRunspace()
$runspace.Open()
$psServer = [PowerShell]::Create()
$psServer.Runspace = $runspace
[void]$psServer.AddScript({
    param($State, $Port)
    $mimeMap = @{
        ".html" = "text/html; charset=utf-8"
        ".js"   = "application/javascript; charset=utf-8"
        ".wasm" = "application/wasm"
        ".pck"  = "application/octet-stream"
        ".png"  = "image/png"
        ".jpg"  = "image/jpeg"
        ".jpeg" = "image/jpeg"
        ".svg"  = "image/svg+xml"
        ".mp3"  = "audio/mpeg"
        ".json" = "application/json; charset=utf-8"
        ".css"  = "text/css; charset=utf-8"
    }
    $listener = New-Object System.Net.HttpListener
    $listener.Prefixes.Add("http://127.0.0.1:$Port/")
    try {
        $listener.Start()
        while (-not $State.Stop) {
            $async = $listener.BeginGetContext($null, $null)
            while (-not $async.AsyncWaitHandle.WaitOne(100)) {
                if ($State.Stop) { break }
            }
            if ($State.Stop) { break }
            $ctx = $listener.EndGetContext($async)
            $reqPath = $ctx.Request.Url.AbsolutePath.TrimStart('/')
            if ([string]::IsNullOrEmpty($reqPath)) { $reqPath = "index.html" }
            $reqPath = [Uri]::UnescapeDataString($reqPath).Replace('/', '\')
            if ($reqPath -eq "favicon.ico") {
                $ctx.Response.StatusCode = 204
                $ctx.Response.Close()
                continue
            }
            $fullPath = [System.IO.Path]::GetFullPath((Join-Path $State.DocsDir $reqPath))
            if (-not $fullPath.StartsWith($State.DocsDir, [System.StringComparison]::OrdinalIgnoreCase) -or -not (Test-Path -LiteralPath $fullPath -PathType Leaf)) {
                $ctx.Response.StatusCode = 404
                $ctx.Response.Close()
                continue
            }
            $ext = [System.IO.Path]::GetExtension($fullPath).ToLowerInvariant()
            $ctx.Response.ContentType = if ($mimeMap.ContainsKey($ext)) { $mimeMap[$ext] } else { "application/octet-stream" }
            $bytes = [System.IO.File]::ReadAllBytes($fullPath)
            $ctx.Response.ContentLength64 = $bytes.Length
            $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
            $ctx.Response.Close()
        }
    } catch {
        $State.ServerError = $_.Exception.Message
    } finally {
        if ($listener.IsListening) { $listener.Stop() }
        $listener.Close()
    }
}).AddArgument($sharedState).AddArgument($httpPort)

$serverHandle = $psServer.BeginInvoke()
$browserProc = $null
$ws = $null

try {
    $browserArgs = @(
        "--headless=new",
        "--disable-gpu",
        "--no-first-run",
        "--no-default-browser-check",
        "--mute-audio",
        "--user-data-dir=`"$tempProfile`"",
        "--remote-debugging-port=$cdpPort",
        "about:blank"
    ) -join " "
    $browserProc = Start-Process -FilePath $browserPath -ArgumentList $browserArgs -PassThru -WindowStyle Hidden

    $wsUrl = $null
    $deadline = (Get-Date).AddSeconds(15)
    while ((Get-Date) -lt $deadline) {
        try {
            $targets = Invoke-RestMethod -Uri "http://127.0.0.1:$cdpPort/json/list" -TimeoutSec 2
            $pageTarget = $targets | Where-Object { $_.type -eq "page" -and $_.webSocketDebuggerUrl } | Select-Object -First 1
            if ($pageTarget) {
                $wsUrl = $pageTarget.webSocketDebuggerUrl
                break
            }
        } catch {}
        Start-Sleep -Milliseconds 200
    }

    if (-not (Assert-True ($null -ne $wsUrl) "Failed to connect to headless browser CDP endpoint")) {
        throw "CDP connection timeout"
    }

    $ws = New-Object System.Net.WebSockets.ClientWebSocket
    $cts = New-Object System.Threading.CancellationTokenSource(30000)
    $ws.ConnectAsync([Uri]$wsUrl, $cts.Token).GetAwaiter().GetResult()

    $cdpNextId = 1
    $consoleErrors = New-Object System.Collections.Generic.List[string]
    $pageExceptions = New-Object System.Collections.Generic.List[string]

    function Read-CdpFrame {
        param([int]$TimeoutMs = 5000)
        $ms = New-Object System.IO.MemoryStream
        $buf = New-Object byte[] 65536
        $seg = New-Object System.ArraySegment[byte]($buf, 0, $buf.Length)
        $readCts = New-Object System.Threading.CancellationTokenSource($TimeoutMs)
        do {
            $res = $ws.ReceiveAsync($seg, $readCts.Token).GetAwaiter().GetResult()
            if ($res.Count -gt 0) {
                $ms.Write($buf, 0, $res.Count)
            }
        } while (-not $res.EndOfMessage)
        return [System.Text.Encoding]::UTF8.GetString($ms.ToArray())
    }

    function Process-CdpEvent {
        param($Obj)
        if (-not $Obj.method) { return }
        if ($Obj.method -eq "Runtime.exceptionThrown") {
            $desc = $Obj.params.exceptionDetails.text
            if ($Obj.params.exceptionDetails.exception -and $Obj.params.exceptionDetails.exception.description) {
                $desc += ": " + $Obj.params.exceptionDetails.exception.description
            }
            $pageExceptions.Add($desc)
        } elseif ($Obj.method -eq "Runtime.consoleAPICalled") {
            if ($Obj.params.type -eq "error") {
                $parts = @()
                foreach ($a in $Obj.params.args) {
                    if ($null -ne $a.value) { $parts += [string]$a.value }
                    elseif ($null -ne $a.description) { $parts += [string]$a.description }
                }
                $consoleErrors.Add(($parts -join " "))
            }
        } elseif ($Obj.method -eq "Log.entryAdded") {
            if ($Obj.params.entry.level -eq "error") {
                $consoleErrors.Add("[Log] $($Obj.params.entry.text)")
            }
        }
    }

    function Invoke-Cdp {
        param([string]$Method, [hashtable]$Params = @{})
        $id = $script:cdpNextId++
        $payload = @{ id = $id; method = $Method; params = $Params } | ConvertTo-Json -Depth 10 -Compress
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($payload)
        $seg = New-Object System.ArraySegment[byte]($bytes, 0, $bytes.Length)
        $sendCts = New-Object System.Threading.CancellationTokenSource(5000)
        $ws.SendAsync($seg, [System.Net.WebSockets.WebSocketMessageType]::Text, $true, $sendCts.Token).GetAwaiter().GetResult()

        while ($true) {
            $raw = Read-CdpFrame -TimeoutMs 15000
            $obj = $raw | ConvertFrom-Json
            if ($null -ne $obj.id -and [int]$obj.id -eq $id) {
                if ($obj.error) {
                    throw "CDP error on $($Method): $($obj.error.message)"
                }
                return $obj.result
            }
            Process-CdpEvent -Obj $obj
        }
    }

    $script:cdpNextId = 1
    Invoke-Cdp -Method "Runtime.enable" | Out-Null
    Invoke-Cdp -Method "Log.enable" | Out-Null
    Invoke-Cdp -Method "Page.enable" | Out-Null

    $targetUrl = "http://127.0.0.1:$httpPort/index.html"
    Write-Host "  Navigating to $targetUrl ..."
    Invoke-Cdp -Method "Page.navigate" -Params @{ url = $targetUrl } | Out-Null

    $booted = $false
    $bootDeadline = (Get-Date).AddSeconds(25)
    while ((Get-Date) -lt $bootDeadline) {
        Start-Sleep -Milliseconds 350
        $evalRes = Invoke-Cdp -Method "Runtime.evaluate" -Params @{
            expression = "(function(){ var c = document.querySelector('canvas'); return { ready: document.readyState, hasSpeech: typeof window.hbSpeech === 'object', hasCanvas: Boolean(c), cw: c ? c.width : 0, ch: c ? c.height : 0 }; })()"
            returnByValue = $true
        }
        $val = $evalRes.result.value
        if ($val -and $val.ready -eq "complete" -and $val.hasSpeech -and $val.hasCanvas -and $val.cw -gt 0 -and $val.ch -gt 0) {
            $booted = $true
            break
        }
    }

    Assert-True $booted "Godot Web canvas + window.hbSpeech did not finish booting within 25s" | Out-Null

    # Give Godot 2s after canvas appears to verify no post-boot runtime exceptions/console errors
    Start-Sleep -Seconds 2

    # Run window.hbSpeech R4 assertions in browser JS context
    $speechJs = @'
(function() {
  var res = { ok: true, errors: [] };
  function chk(cond, msg) {
    if (!cond) { res.ok = false; res.errors.push(msg); }
  }
  var sp = window.hbSpeech;
  chk(Boolean(sp), "window.hbSpeech missing");
  if (!sp) return res;

  chk(typeof sp.isMaleVoice === "function", "hbSpeech.isMaleVoice missing");
  chk(typeof sp.getBuddyProfile === "function", "hbSpeech.getBuddyProfile missing");
  chk(typeof sp.pickFemaleVoice === "function", "hbSpeech.pickFemaleVoice missing");

  var buddies = ["bunny", "cat", "dog", "dino", "shark", "bear", "pig"];
  var sigs = {};
  if (typeof sp.getBuddyProfile === "function") {
    buddies.forEach(function(id) {
      var p = sp.getBuddyProfile(id);
      chk(p && typeof p === "object", "Missing buddy profile for " + id);
      if (p) {
        var sig = JSON.stringify(p);
        chk(!sigs[sig], "Duplicate buddy profile for " + id + " and " + sigs[sig]);
        sigs[sig] = id;
      }
    });
  }

  if (typeof sp.isMaleVoice === "function") {
    ["Microsoft David Desktop", "Daniel", "Mark", "Guy", "George", "Kangkang (zh-CN Male)"].forEach(function(name) {
      chk(sp.isMaleVoice(name) === true, "isMaleVoice must reject " + name);
    });
    ["Microsoft Zira Desktop", "Microsoft Tracy Desktop", "Samantha", "Female", "Google US English Female"].forEach(function(name) {
      chk(sp.isMaleVoice(name) === false, "isMaleVoice must allow " + name);
    });
  }

  if (typeof sp.pickFemaleVoice === "function") {
    var synth = [
      { name: "Microsoft David Desktop", lang: "en-US", voiceURI: "david" },
      { name: "Kangkang (zh-CN Male)", lang: "zh-CN", voiceURI: "kangkang" },
      { name: "Microsoft Zira Desktop", lang: "en-US", voiceURI: "zira" },
      { name: "Microsoft Tracy Desktop (zh-HK)", lang: "zh-HK", voiceURI: "tracy" }
    ];
    var vEn = sp.pickFemaleVoice(false, "mandarin", "bunny", synth);
    chk(vEn && vEn.name === "Microsoft Zira Desktop", "Expected Zira for EN, got " + (vEn ? vEn.name : "null"));

    var vZhMan = sp.pickFemaleVoice(true, "mandarin", "bunny", synth);
    chk(vZhMan && vZhMan.name === "Microsoft Tracy Desktop (zh-HK)", "Expected Tracy (not Kangkang) for ZH mandarin, got " + (vZhMan ? vZhMan.name : "null"));

    var vZhCan = sp.pickFemaleVoice(true, "cantonese", "cat", synth);
    chk(vZhCan && vZhCan.name === "Microsoft Tracy Desktop (zh-HK)", "Expected Tracy for ZH cantonese, got " + (vZhCan ? vZhCan.name : "null"));

    var maleOnly = [
      { name: "Microsoft David Desktop", lang: "en-US", voiceURI: "david" },
      { name: "Daniel", lang: "en-GB", voiceURI: "daniel" },
      { name: "Kangkang (zh-CN Male)", lang: "zh-CN", voiceURI: "kangkang" }
    ];
    chk(sp.pickFemaleVoice(false, "mandarin", "bunny", maleOnly) === null, "Male-only EN list must return null");
    chk(sp.pickFemaleVoice(true, "mandarin", "bunny", maleOnly) === null, "Male-only ZH list must return null");
  }

  // R6 & R10 iPad Safari Audio, TTS, Studio English Voice Pack, Safe-Area & localStorage bridge checks
  chk(typeof sp.isReady === "function", "hbSpeech.isReady missing");
  chk(typeof sp.warmUp === "function", "hbSpeech.warmUp missing");
  chk(typeof sp.hasVoicePack === "function", "hbSpeech.hasVoicePack missing");
  chk(typeof sp.previewVoice === "function", "hbSpeech.previewVoice missing");
  chk(sp.hasVoicePack() === true, "hbSpeech.hasVoicePack() must be true after manifest preload");
  chk(window.hbAudio && typeof window.hbAudio.unlock === "function" && typeof window.hbAudio.isUnlocked === "function", "hbAudio unlock API missing");
  try { window.hbAudio.unlock(); sp.warmUp(); } catch (e) { chk(false, "Audio/TTS unlock threw: " + e); }

  chk(window.hbViewport && typeof window.hbViewport.info === "function", "hbViewport.info missing");
  if (window.hbViewport && typeof window.hbViewport.info === "function") {
    var vp = JSON.parse(window.hbViewport.info());
    ["w", "h", "touch", "ios", "dpr", "safeTop", "safeBottom", "safeLeft", "safeRight"].forEach(function(k) {
      chk(Object.prototype.hasOwnProperty.call(vp, k), "hbViewport.info missing field: " + k);
    });
  }

  chk(window.hbStorage && typeof window.hbStorage.set === "function" && typeof window.hbStorage.get === "function", "hbStorage API missing");
  if (window.hbStorage) {
    var testKey = "hb-verify-persist-test";
    var testVal = JSON.stringify({ unlocked_stickers: ["s1"], unlocked_music: ["m1"] });
    chk(window.hbStorage.set(testKey, testVal) === true, "hbStorage.set failed");
    chk(window.hbStorage.get(testKey) === testVal, "hbStorage.get round-trip mismatch");
    try { window.localStorage.removeItem(testKey); } catch (_) {}
  }
  return res;
})()
'@

    $speechEval = Invoke-Cdp -Method "Runtime.evaluate" -Params @{
        expression = $speechJs
        returnByValue = $true
    }
    $sVal = $speechEval.result.value
    if ($sVal -and $sVal.errors) {
        foreach ($e in $sVal.errors) {
            Assert-True $false "Web hbSpeech check failed: $e" | Out-Null
        }
    }
    Assert-True ($null -ne $sVal -and $sVal.ok -eq $true) "window.hbSpeech browser verification failed" | Out-Null

    Assert-True ($pageExceptions.Count -eq 0) "Uncaught browser exceptions: $($pageExceptions -join ' | ')" | Out-Null
    Assert-True ($consoleErrors.Count -eq 0) "Browser console errors: $($consoleErrors -join ' | ')" | Out-Null
}
finally {
    $sharedState.Stop = $true
    if ($ws -and $ws.State -eq [System.Net.WebSockets.WebSocketState]::Open) {
        try {
            $closeCts = New-Object System.Threading.CancellationTokenSource(2000)
            $ws.CloseAsync([System.Net.WebSockets.WebSocketCloseStatus]::NormalClosure, "done", $closeCts.Token).GetAwaiter().GetResult()
        } catch {}
    }
    if ($ws) { $ws.Dispose() }
    if ($browserProc -and -not $browserProc.HasExited) {
        Stop-Process -Id $browserProc.Id -Force -ErrorAction SilentlyContinue
    }
    try { $psServer.EndInvoke($serverHandle) | Out-Null } catch {}
    $psServer.Dispose()
    $runspace.Close()
    $runspace.Dispose()
    Remove-Item -LiteralPath $tempProfile -Recurse -Force -ErrorAction SilentlyContinue
}

if (-not [string]::IsNullOrEmpty($sharedState.ServerError)) {
    Assert-True $false "Local HTTP server error: $($sharedState.ServerError)" | Out-Null
}

Write-Host "=== verify_web summary: $($script:Checks) checks, $($script:Failures.Count) failures ==="
if ($script:Failures.Count -gt 0) {
    exit 1
}
Write-Host "ALL WEB CHECKS PASSED"
exit 0
