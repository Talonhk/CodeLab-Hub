# Coding Lab Repository Layout

This repository is organized by language so each language can map cleanly to its own Kubernetes runtime pod and working folder.

## Structure

- languages/cpp
- languages/go
- languages/javascript
- languages/php
- languages/python
- languages/java

## Cluster mapping

- Python workloads: languages/python
- JavaScript workloads: languages/javascript
- Go workloads: languages/go
- PHP workloads: languages/php
- Java workloads: languages/java
- C++ workloads: languages/cpp

The MySQL service is deployed per cluster in namespace `database` by default and is reachable by service name. A shared database across clusters remains a future configuration decision.

The Dev Container workspace is the source of truth. Opening a language pod copies that language's repository folder into `/workspace/languages/<language>` with `kubectl cp`; it is not a live mount, deleted local files may remain until the pod is recreated, and pod edits do not sync back. Edit files in the repository checkout and use Git there.

## Standard startup pattern (recommended)

Use the repo-backed startup scripts so each language folder can start required services and open its container shell consistently.

From `practice/languages` in the Dev Container:

```powershell
pwsh -NoProfile -File ./start-services.ps1 -Action up
pwsh -NoProfile -File ./start-services.ps1 -Action status
pwsh -NoProfile -File ./start-services.ps1 -Action restart
```

From any language folder:

```powershell
pwsh -NoProfile -File ./start.ps1
```

This pattern keeps startup logic version-controlled in this repository and backed up to GitHub.

## Natural command aliases

If you want command-style prompts like "do some Java work", use:

```powershell
dosome java
do-work python
```

Install/update those aliases with:

```powershell
pwsh -NoProfile -File ../../devops/zarf-testing/install-language-aliases.ps1
```
