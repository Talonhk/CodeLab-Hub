function Sync-LanguageWorkspace {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [ValidateSet('cpp', 'go', 'java', 'javascript', 'php', 'python')]
        [string]$Language,
        [Parameter(Mandatory = $true)]
        [string]$RepositoryRoot
    )

    $ErrorActionPreference = 'Stop'

    $languageMap = @{
        cpp = @{ Folder = 'cpp'; Deployment = 'cpp-test' }
        go = @{ Folder = 'go'; Deployment = 'go-test' }
        java = @{ Folder = 'java'; Deployment = 'java-test' }
        javascript = @{ Folder = 'javascript'; Deployment = 'node-test' }
        php = @{ Folder = 'php'; Deployment = 'php-test' }
        python = @{ Folder = 'python'; Deployment = 'python-test' }
    }
    $languageConfig = $languageMap[$Language]

    $languagesRoot = Join-Path (Join-Path $RepositoryRoot 'practice') 'languages'
    $sourcePath = Join-Path $languagesRoot $languageConfig.Folder
    if (-not (Test-Path $sourcePath -PathType Container)) {
        throw "Language workspace not found: $sourcePath"
    }

    $kubectlCmd = Get-Command kubectl -ErrorAction SilentlyContinue
    if (-not $kubectlCmd) {
        throw 'kubectl not found. Install kubectl or add it to PATH.'
    }
    $kubectl = $kubectlCmd.Source
    $deployment = $languageConfig.Deployment

    & $kubectl -n apps rollout status "deployment/$deployment" --timeout=180s | Out-Host
    if ($LASTEXITCODE -ne 0) {
        throw "Deployment is not ready: $deployment"
    }

    $podNames = @(
        & $kubectl -n apps get pods `
            -l "app=$deployment" `
            --field-selector=status.phase=Running `
            --sort-by=.metadata.creationTimestamp `
            -o name
    )
    if ($LASTEXITCODE -ne 0) {
        throw "Unable to find a running pod for deployment: $deployment"
    }
    if ($podNames.Count -eq 0) {
        throw "No running pod found for deployment: $deployment"
    }
    $pod = ([string]$podNames[-1]).Trim() -replace '^pod/', ''

    $remotePath = "/workspace/languages/$($languageConfig.Folder)"
    Write-Host "Syncing $sourcePath to pod $pod at $remotePath..."

    & $kubectl exec -n apps $pod -- mkdir -p /workspace/languages
    if ($LASTEXITCODE -ne 0) {
        throw 'Unable to prepare the pod workspace directory.'
    }

    & $kubectl cp -n apps $sourcePath "${pod}:/workspace/languages"
    if ($LASTEXITCODE -ne 0) {
        throw "Unable to sync language workspace to pod: $pod"
    }

    Write-Host 'Workspace sync complete. Edit source in the Dev Container; pod changes are not copied back.'
    $pod
}
