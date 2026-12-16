param(
    [string] $TesteUtc,
    [switch] $Simular
)

$ErrorActionPreference = 'Stop'
$remote = 'https://github.com/juanjitsu/Automacao_culture.git'
$agora = [DateTimeOffset]::UtcNow
if ($TesteUtc) {
    $horario = [DateTimeOffset]::ParseExact(
        $TesteUtc, "yyyy-MM-dd'T'HH:mm:ss'Z'",
        [Globalization.CultureInfo]::InvariantCulture,
        [Globalization.DateTimeStyles]::AssumeUniversal)
} else {
    $workflow = Join-Path $PSScriptRoot '.github/workflows/post_leglocks.yml'
    $horarios = Select-String -LiteralPath $workflow -Pattern '^\s*- cron: "(\d{1,2}) (\d{1,2}) \* \* \*"'
    $horario = $horarios | ForEach-Object {
        $minuto = [int] $_.Matches[0].Groups[1].Value
        $hora = [int] $_.Matches[0].Groups[2].Value
        $slot = [DateTimeOffset]::new($agora.Year, $agora.Month, $agora.Day, $hora, $minuto, 0, [TimeSpan]::Zero)
        if ($slot -gt $agora) { $slot = $slot.AddDays(-1) }
        $slot
    } | Sort-Object -Descending | Select-Object -First 1
}

if (!$horario -or $agora -lt $horario -or ($agora - $horario).TotalMinutes -ge 15) {
    if ($Simular -and $horario) { Write-Output "Fora do horario: $horario" }
    exit 0
}

$tag = 'leglocks-auto-' + $horario.ToString("yyyyMMdd'T'HHmm'Z'")
$ref = "refs/tags/$tag"
if ($Simular) {
    Write-Output $ref
    exit 0
}

$env:GIT_TERMINAL_PROMPT = '0'
$env:GCM_INTERACTIVE = 'Never'
$git = (Get-Command git.exe -CommandType Application).Source
$origin = & $git -C $PSScriptRoot remote get-url origin
if ($LASTEXITCODE -ne 0 -or $origin -cne $remote) { throw 'Repositorio Leglocks inesperado.' }
$existente = & $git -C $PSScriptRoot ls-remote $remote $ref
if ($LASTEXITCODE -ne 0) { throw 'Nao foi possivel consultar o disparo no GitHub.' }
if ($existente) { exit 0 }

$linha = & $git -C $PSScriptRoot ls-remote --exit-code $remote refs/heads/main
if ($LASTEXITCODE -ne 0 -or $linha -notmatch '^([0-9a-f]{40})\s+refs/heads/main$') {
    throw 'Nao foi possivel identificar a main do Leglocks.'
}
$commit = $Matches[1]
& $git -C $PSScriptRoot fetch --no-tags --no-write-fetch-head $remote $commit
if ($LASTEXITCODE -ne 0) { throw 'Nao foi possivel obter o commit do publicador.' }
& $git -C $PSScriptRoot push $remote "${commit}:${ref}"
if ($LASTEXITCODE -ne 0) { throw 'Nao foi possivel enviar o disparo ao GitHub.' }
