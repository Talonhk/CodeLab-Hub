param(
	[ValidateSet('shell', 'api', 'list', 'add', 'delete')]
	[string]$Mode = 'shell',
	[string]$Message,
	[long]$Id
)

$ErrorActionPreference = 'Stop'
$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $scriptRoot 'sync-language-workspace.ps1')
$workspaceRoot = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $scriptRoot))

Write-Host "Target container: java-test"
Write-Host "Database: mysql.database.svc.cluster.local:3306"

$kubectlCmd = Get-Command kubectl -ErrorAction SilentlyContinue
if (-not $kubectlCmd) {
	throw 'kubectl not found. Install kubectl or add it to PATH.'
}
$kubectl = $kubectlCmd.Source
$pod = Sync-LanguageWorkspace -Language java -RepositoryRoot $workspaceRoot

if ($Mode -eq 'shell') {
	$shellCmd = "cd /workspace/languages/java && export PS1='[java-test] \\u@\\h:\\w\\$ '; exec bash --noprofile --norc -i"
	Write-Host "Launching container shell with prompt marker [java-test]..."
	& $kubectl exec -it -n apps $pod -- bash --noprofile --norc -lc $shellCmd
	if ($LASTEXITCODE -ne 0) { throw 'Failed to launch java shell in pod.' }
	exit $LASTEXITCODE
}

switch ($Mode) {
	'api' {
		Write-Host 'Starting REST API on port 8080 inside java-test pod...'
		Write-Host 'Use port-forward in another terminal: kubectl port-forward -n apps deploy/java-test 8080:8080'
		& $kubectl exec -it -n apps $pod -- bash -lc "cd /workspace/languages/java && mvn -q spring-boot:run"
		if ($LASTEXITCODE -ne 0) { throw 'Failed to start Java REST API.' }
	}
	'list' {
		& $kubectl exec -n apps $pod -- bash -lc "cd /workspace/languages/java && mvn -q -DskipTests -Dexec.args='list --spring.main.web-application-type=none' compile exec:java"
		if ($LASTEXITCODE -ne 0) { throw 'Failed to run Java list command.' }
	}
	'add' {
		if (-not $Message) {
			$Message = "Hello from launcher at $(Get-Date -Format o)"
		}
		& $kubectl exec -n apps $pod -- env CLI_MESSAGE="$Message" bash -lc "cd /workspace/languages/java && mvn -q -DskipTests -Dexec.args='add --spring.main.web-application-type=none' compile exec:java"
		if ($LASTEXITCODE -ne 0) { throw 'Failed to run Java add command.' }
	}
	'delete' {
		if (-not $Id) {
			throw 'delete mode requires -Id <messageId>'
		}
		& $kubectl exec -n apps $pod -- env CLI_ID="$Id" bash -lc "cd /workspace/languages/java && mvn -q -DskipTests -Dexec.args='delete --spring.main.web-application-type=none' compile exec:java"
		if ($LASTEXITCODE -ne 0) { throw 'Failed to run Java delete command.' }
	}
}
