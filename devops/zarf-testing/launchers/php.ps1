$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'sync-language-workspace.ps1')
$workspaceRoot = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $PSScriptRoot))
$pod = Sync-LanguageWorkspace -Language php -RepositoryRoot $workspaceRoot

Write-Host 'Opening PHP workspace in the pod.'
Write-Host "Target container: php-test"
Write-Host "Database: mysql.database.svc.cluster.local:3306"

$shellCmd = "cd /workspace/languages/php && export PS1='[php-test] \\u@\\h:\\w\\$ '; exec bash --noprofile --norc -i"
Write-Host "Launching container shell with prompt marker [php-test]..."
& kubectl exec -it -n apps $pod -- bash --noprofile --norc -lc $shellCmd
if ($LASTEXITCODE -ne 0) { throw 'Failed to launch PHP shell in pod.' }
