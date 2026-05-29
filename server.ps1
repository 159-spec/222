$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add('http://localhost:6666/')
$listener.Start()
Write-Host 'Server running on http://localhost:6666'
while ($listener.IsListening) {
    $context = $listener.GetContext()
    $request = $context.Request
    $response = $context.Response
    $path = $request.Url.AbsolutePath
    if ($path -eq '/') { $path = '/index.html' }
    $fullPath = Join-Path 'f:\trae' $path.Replace('/', '\')
    if (Test-Path $fullPath) {
        $content = Get-Content $fullPath -Raw -Encoding UTF8
        $buffer = [System.Text.Encoding]::UTF8.GetBytes($content)
        $response.ContentType = if ($fullPath -match '\.js$') { 'application/javascript' } else { 'text/html' }
    } else {
        $buffer = [System.Text.Encoding]::UTF8.GetBytes('Not Found')
        $response.StatusCode = 404
    }
    $response.ContentLength64 = $buffer.Length
    $response.OutputStream.Write($buffer, 0, $buffer.Length)
    $response.Close()
}
