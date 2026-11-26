$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'sync-language-workspace.ps1')
$workspaceRoot = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $PSScriptRoot))
$pod = Sync-LanguageWorkspace -Language python -RepositoryRoot $workspaceRoot

Write-Host 'Opening Python workspace in the pod.'
Write-Host "Target container: python-test"
Write-Host "Database: mysql.database.svc.cluster.local:3306"

$shellCmd = "cd /workspace/languages/python && export PS1='[python-test] \\u@\\h:\\w\\$ '; exec bash --noprofile --norc -i"
Write-Host "Launching container shell with prompt marker [python-test]..."
& kubectl exec -it -n apps $pod -- bash --noprofile --norc -lc $shellCmd
if ($LASTEXITCODE -ne 0) { throw 'Failed to launch Python shell in pod.' }
