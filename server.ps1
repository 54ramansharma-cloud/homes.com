param (
    [int]$Port = 5500
)

$rootDir = $PSScriptRoot
if (-not $rootDir) { $rootDir = (Get-Location).Path }

$mimeTypes = @{
    ".html" = "text/html; charset=utf-8"
    ".htm"  = "text/html; charset=utf-8"
    ".css"  = "text/css; charset=utf-8"
    ".js"   = "application/javascript; charset=utf-8"
    ".json" = "application/json; charset=utf-8"
    ".png"  = "image/png"
    ".jpg"  = "image/jpeg"
    ".jpeg" = "image/jpeg"
    ".gif"  = "image/gif"
    ".svg"  = "image/svg+xml"
    ".webp" = "image/webp"
    ".avif" = "image/avif"
    ".xml"  = "application/xml; charset=utf-8"
    ".txt"  = "text/plain; charset=utf-8"
    ".ico"  = "image/x-icon"
    ".woff" = "font/woff"
    ".woff2"= "font/woff2"
    ".ttf"  = "font/ttf"
    ".env"  = "text/plain; charset=utf-8"
}

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Port/")
$listener.Prefixes.Add("http://127.0.0.1:$Port/")
$listener.Start()

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "  Home Diagnostic & Imaging Center Local Server" -ForegroundColor Green
Write-Host "  Running at: http://localhost:$Port/" -ForegroundColor Yellow
Write-Host "  Press Ctrl+C to stop" -ForegroundColor Gray
Write-Host "==========================================" -ForegroundColor Cyan

try {
    while ($listener.IsListening) {
        try {
            $context = $listener.GetContext()
            $request = $context.Request
            $response = $context.Response

            # API Endpoints for Saving Data to Disk Files
            if ($request.HttpMethod -eq "POST" -and $request.Url.LocalPath -eq "/api/save-feedback") {
                $reader = New-Object System.IO.StreamReader($request.InputStream, [System.Text.Encoding]::UTF8)
                $jsonStr = $reader.ReadToEnd()
                $feedbackData = $jsonStr | ConvertFrom-Json
                
                $dataPath = Join-Path $rootDir "data\feedbacks.json"
                $list = @()
                if (Test-Path $dataPath) {
                    $raw = Get-Content $dataPath -Raw
                    if ($raw) { $list = @($raw | ConvertFrom-Json) }
                }
                $list = @($feedbackData) + $list
                $list | ConvertTo-Json -Depth 5 | Set-Content $dataPath -Encoding UTF8

                $respObj = @{ success = $true; message = "Feedback saved to file" } | ConvertTo-Json
                $respBytes = [System.Text.Encoding]::UTF8.GetBytes($respObj)
                $response.ContentType = "application/json; charset=utf-8"
                $response.ContentLength64 = $respBytes.Length
                $response.StatusCode = 200
                $response.OutputStream.Write($respBytes, 0, $respBytes.Length)
                $response.Close()
                continue
            }

            if ($request.HttpMethod -eq "POST" -and $request.Url.LocalPath -eq "/api/save-booking") {
                $reader = New-Object System.IO.StreamReader($request.InputStream, [System.Text.Encoding]::UTF8)
                $jsonStr = $reader.ReadToEnd()
                $bookingData = $jsonStr | ConvertFrom-Json
                
                $dataPath = Join-Path $rootDir "data\appointments.json"
                $list = @()
                if (Test-Path $dataPath) {
                    $raw = Get-Content $dataPath -Raw
                    if ($raw) { $list = @($raw | ConvertFrom-Json) }
                }
                $list = @($bookingData) + $list
                $list | ConvertTo-Json -Depth 5 | Set-Content $dataPath -Encoding UTF8

                $respObj = @{ success = $true; message = "Booking saved to file" } | ConvertTo-Json
                $respBytes = [System.Text.Encoding]::UTF8.GetBytes($respObj)
                $response.ContentType = "application/json; charset=utf-8"
                $response.ContentLength64 = $respBytes.Length
                $response.StatusCode = 200
                $response.OutputStream.Write($respBytes, 0, $respBytes.Length)
                $response.Close()
                continue
            }

            $rawPath = $request.Url.LocalPath.TrimStart('/')
            if ([string]::IsNullOrWhiteSpace($rawPath)) {
                $rawPath = "index.html"
            }

            # sanitize path
            $decodedPath = [System.Uri]::UnescapeDataString($rawPath)
            $filePath = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($rootDir, $decodedPath))

            # clean SPA route aliases without Soft-404s on invalid URLs
            if (-not [System.IO.File]::Exists($filePath)) {
                $cleanRoute = $rawPath.TrimEnd('/').ToLower()
                if ($cleanRoute -in @("booking", "services", "packages")) {
                    $filePath = [System.IO.Path]::Combine($rootDir, "index.html")
                } elseif ([System.IO.File]::Exists($filePath + ".html")) {
                    $filePath = $filePath + ".html"
                } elseif ($cleanRoute -and -not $cleanRoute.StartsWith("locations/")) {
                    $locCandidate = [System.IO.Path]::Combine($rootDir, "locations", ($cleanRoute -replace '/', '\') + ".html")
                    if ([System.IO.File]::Exists($locCandidate)) {
                        $filePath = $locCandidate
                    }
                }
            }

            if ($filePath.StartsWith($rootDir, [System.StringComparison]::OrdinalIgnoreCase) -and [System.IO.File]::Exists($filePath)) {
                $ext = [System.IO.Path]::GetExtension($filePath).ToLower()
                $mime = if ($mimeTypes.ContainsKey($ext)) { $mimeTypes[$ext] } else { "application/octet-stream" }
                
                $bytes = [System.IO.File]::ReadAllBytes($filePath)
                $response.Headers.Add("Cache-Control", "no-store, no-cache, must-revalidate")
                $response.ContentType = $mime
                $response.ContentLength64 = [long]$bytes.Length
                $response.StatusCode = 200
                $response.OutputStream.Write($bytes, 0, $bytes.Length)
            } else {
                $notFoundPath = [System.IO.Path]::Combine($rootDir, "404.html")
                $response.StatusCode = 404
                if ([System.IO.File]::Exists($notFoundPath)) {
                    $errBytes = [System.IO.File]::ReadAllBytes($notFoundPath)
                    $response.ContentType = "text/html; charset=utf-8"
                } else {
                    $errBytes = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found")
                    $response.ContentType = "text/plain"
                }
                $response.ContentLength64 = [long]$errBytes.Length
                $response.OutputStream.Write($errBytes, 0, $errBytes.Length)
            }
            $response.Close()
        } catch {
            Write-Host "Request notice: $($_.Exception.Message)" -ForegroundColor Gray
            try { $response.Close() } catch {}
        }
    }
} finally {
    $listener.Stop()
    $listener.Close()
}
