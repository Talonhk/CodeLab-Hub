# Coding Lab launchers

The launchers open interactive shells in the language pods. Run them from the Linux Dev Container so Windows, macOS, and Linux use the same PowerShell 7 and Kubernetes tools.

## Prerequisites

- The Dev Container is open and `kubectl` is available.
- The desired local k3d or QNAP K3s context is configured in kubeconfig.
- The `apps` namespace deployments are running.

Select and verify the cluster context:

```bash
kubectl config get-contexts
kubectl config use-context <context-name>
kubectl config current-context
kubectl get pods -n apps
```

## Language deployments

| Language | Kubernetes deployment |
|---|---|
| Python | `python-test` |
| JavaScript | `node-test` |
| Go | `go-test` |
| PHP | `php-test` |
| Java | `java-test` |
| C++ | `cpp-test` |

These are runtime pods. On launch, the selected language folder is copied into `/workspace/languages/<language>` in its pod using `kubectl cp`. This is a one-way sync, not a live mount; deleted local files may remain in the pod until it is recreated. Edit and commit source files from the Dev Container workspace.

## Launch a language shell

From the Dev Container working directory (`/workspaces/CodeLab-Hub/devops/zarf-testing`):

```bash
pwsh -NoProfile -File ./open-language.ps1 python
pwsh -NoProfile -File ./open-language.ps1 javascript
pwsh -NoProfile -File ./open-language.ps1 go
pwsh -NoProfile -File ./open-language.ps1 php
pwsh -NoProfile -File ./open-language.ps1 java
pwsh -NoProfile -File ./open-language.ps1 cpp
```

To run a Java CLI mode:

```bash
pwsh -NoProfile -File ./launchers/java.ps1 -Mode list
pwsh -NoProfile -File ./launchers/java.ps1 -Mode add -Message "hello"
```

## Validate and deploy

```bash
pwsh -NoProfile -File ./safe-k8s.ps1 status
pwsh -NoProfile -File ./safe-k8s.ps1 validate
pwsh -NoProfile -File ./safe-k8s.ps1 apply
```

## Java API

In one Dev Container terminal, start the API mode:

```bash
pwsh -NoProfile -File ./launchers/java.ps1 -Mode api
```

In another terminal, forward the service:

```bash
kubectl port-forward -n apps deploy/java-test 8080:8080
```

The API is available at `http://127.0.0.1:8080/api/messages`. A client outside the Dev Container may need to use the host's forwarded port or a remote-development connection.

## Troubleshooting

- If `kubectl` is unavailable or cannot connect, check the active context and kubeconfig mount.
- If a launcher reports a missing pod, check the deployment and pod state:

```bash
kubectl get deploy -n apps
kubectl get pods -n apps
```

- After manifest changes, validate before applying:

```bash
pwsh -NoProfile -File ./safe-k8s.ps1 validate
pwsh -NoProfile -File ./safe-k8s.ps1 apply
```

The restore workflow and the `safe-k8s.ps1 java-api` helper still use machine-specific behavior and are not part of the cross-platform daily flow yet.

