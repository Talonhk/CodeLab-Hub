$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'sync-language-workspace.ps1')
$workspaceRoot = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $PSScriptRoot))
$pod = Sync-LanguageWorkspace -Language javascript -RepositoryRoot $workspaceRoot

Write-Host 'Opening JavaScript workspace in the pod.'
Write-Host "Target container: node-test"
Write-Host "Database: mysql.database.svc.cluster.local:3306"

$shellCmd = "cd /workspace/languages/javascript && export PS1='[node-test] \\u@\\h:\\w\\$ '; exec bash --noprofile --norc -i"
Write-Host "Launching container shell with prompt marker [node-test]..."
& kubectl exec -it -n apps $pod -- bash --noprofile --norc -lc $shellCmd
if ($LASTEXITCODE -ne 0) { throw 'Failed to launch JavaScript shell in pod.' }
