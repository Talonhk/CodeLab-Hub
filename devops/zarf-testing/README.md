# Coding Lab

This folder contains the local lab environment for the Coding-lab Kubernetes cluster.

For the cross-platform Dev Container workflow, use [`.devcontainer/README.md`](.devcontainer/README.md). The Windows Credential Manager and backup-path examples later in this document remain Windows-specific.

## Coding-lab workloads

- Helm release: `coding-lab`
- Cluster context: select the local k3d or QNAP K3s context from kubeconfig
- Namespace layout:
  - database
  - apps
  - tools

## Recommended Dev Container Flow

Use the Dev Container as your control-plane workspace. Kubernetes nodes run outside the Dev Container: in a local k3d cluster backed by the host Docker engine, or in the QNAP Container Station K3s cluster. Local k3d cluster creation remains host-managed; the Dev Container supplies the Kubernetes and Helm tools.

The same Dev Container can target either cluster through kubeconfig. Select the intended context before running commands; service startup uses the current context by default and no longer assumes a Windows- or machine-specific context name.

```bash
kubectl config get-contexts
kubectl config use-context <context-name>
```

Dev Container config files:

- `.devcontainer/devcontainer.json`
- `.devcontainer/Dockerfile`
- `.devcontainer/README.md`

After opening this repo in the Dev Container, run:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File /workspaces/CodeLab-Hub/devops/zarf-testing/safe-k8s.ps1 status
```

Then validate/apply as needed:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File /workspaces/CodeLab-Hub/devops/zarf-testing/safe-k8s.ps1 validate
pwsh -NoProfile -ExecutionPolicy Bypass -File /workspaces/CodeLab-Hub/devops/zarf-testing/safe-k8s.ps1 apply
```

## Shared services

- MySQL service: mysql.database.svc.cluster.local:3306

## MySQL credentials and local vault

MySQL credentials are stored in Kubernetes Secret `mysql-credentials` and should not be hardcoded in manifests.

Namespace note: Kubernetes secrets are namespace-scoped. The MySQL StatefulSet in `database` and language deployments in `apps` both need a `mysql-credentials` secret in their own namespace.

For Windows local development, credentials are also stored in Windows Credential Manager:

- `CodeLabHub/mysql-root`
- `CodeLabHub/mysql-app`

Read credentials in PowerShell:

```powershell
Import-Module CredentialManager
$root = Get-StoredCredential -Target 'CodeLabHub/mysql-root'
$app = Get-StoredCredential -Target 'CodeLabHub/mysql-app'
$rootUser = $root.UserName
$rootPass = $root.GetNetworkCredential().Password
$appUser = $app.UserName
$appPass = $app.GetNetworkCredential().Password
```

Sync Kubernetes secret from local vault values:

```powershell
Import-Module CredentialManager
$root = Get-StoredCredential -Target 'CodeLabHub/mysql-root'
$app = Get-StoredCredential -Target 'CodeLabHub/mysql-app'

kubectl -n database create secret generic mysql-credentials \
  --from-literal=root-password="$($root.GetNetworkCredential().Password)" \
  --from-literal=app-database='appdb' \
  --from-literal=app-user="$($app.UserName)" \
  --from-literal=app-password="$($app.GetNetworkCredential().Password)" \
  --dry-run=client -o yaml | kubectl apply -f -

kubectl -n apps create secret generic mysql-credentials \
  --from-literal=root-password="$($root.GetNetworkCredential().Password)" \
  --from-literal=app-database='appdb' \
  --from-literal=app-user="$($app.UserName)" \
  --from-literal=app-password="$($app.GetNetworkCredential().Password)" \
  --dry-run=client -o yaml | kubectl apply -f -
```

## Language containers

- python-test -> python
- node-test -> node
- go-test -> Go
- php-test -> PHP
- java-test -> Java
- cpp-test -> C++

These deployments read `DB_NAME`, `DB_USER`, and `DB_PASS` from `apps/mysql-credentials` using `secretKeyRef`.

Quick connectivity verification for all language pods:

```powershell
$deployments = 'python-test','node-test','go-test','php-test','java-test','cpp-test'
foreach ($d in $deployments) {
  kubectl -n apps rollout status deploy/$d --timeout=180s
  kubectl -n apps exec deploy/$d -- bash -lc "echo > /dev/tcp/mysql.database.svc.cluster.local/3306"
  if ($LASTEXITCODE -eq 0) { "$d => OK" } else { "$d => FAIL" }
}
```

## Launchers

Launcher scripts and full usage instructions are documented in:

`launchers/README.md`

Quick start from the Dev Container working directory:

```bash
pwsh -NoProfile -File ./open-language.ps1 python
pwsh -NoProfile -File ./open-language.ps1 javascript
pwsh -NoProfile -File ./open-language.ps1 go
pwsh -NoProfile -File ./open-language.ps1 php
pwsh -NoProfile -File ./open-language.ps1 java
pwsh -NoProfile -File ./open-language.ps1 cpp
```

Single entry command:

```bash
pwsh -NoProfile -File ./open-language.ps1 python
pwsh -NoProfile -File ./open-language.ps1 java -Mode list
```

Optional profile aliases:

```bash
pwsh -NoProfile -File ./install-language-aliases.ps1
```

After opening a new PowerShell 7 terminal, you can run:

```powershell
python
javascript
go
php
java
cpp
```

Natural workflow aliases are also available:

```powershell
dosome java
do-work python
```

## Validate Manifests

Before applying changes, run:

```bash
pwsh -NoProfile -File ./validate-k8s.ps1
```

Safe wrapper command:

```bash
pwsh -NoProfile -File ./safe-k8s.ps1 validate
```

## Apply Manifests

To validate and then apply all lab manifests in a safe order, run:

```bash
pwsh -NoProfile -File ./apply-k8s.ps1
```

Safe wrapper command:

```bash
pwsh -NoProfile -File ./safe-k8s.ps1 apply
```

Optional flags:

- Skip validation: `-SkipValidation`
- Skip rollout checks: `-SkipRolloutCheck`

## K8s Helper Scripts

- `validate-k8s.ps1` - client-side dry-run validation
- `apply-k8s.ps1` - validate, apply, and check rollout status
- `restore-lab.ps1` - restore from the Windows-specific backup path `C:\Users\_\coding-lab-backups`
- `safe-k8s.ps1` - wrapper for `validate|apply|restore|status|java-api`; `java-api` currently uses Windows-specific process launching
- `open-language.ps1` - route to the correct launcher script
- `install-language-aliases.ps1` - install PowerShell aliases for the language names

## Apply with Helm

You can deploy the same workload set using Helm:

```bash
helm upgrade --install coding-lab ./helm/coding-lab
kubectl get ns
kubectl -n database get statefulset,svc,pvc
kubectl -n apps get deploy
kubectl -n tools get configmap,deploy
```

Keep creating `mysql-credentials` in both `database` and `apps` namespaces before rollout.

## Java API quick start

```bash
pwsh -NoProfile -File ./launchers/java.ps1 -Mode api
```

Use this API endpoint directly:

- `http://127.0.0.1:8080/api/messages`

## Snapshot and restore

The current snapshot/restore workflow uses `C:\Users\_\coding-lab-backups` and is Windows-specific. Cross-platform cluster backup and restore remains future work.
