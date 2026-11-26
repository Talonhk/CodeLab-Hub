# Dev Container Setup

The Dev Container is the cross-platform control-plane workspace for Coding Lab. It provides the same Linux-based tools on Windows, macOS, and Linux; Kubernetes clusters run separately and are selected through the mounted kubeconfig.

The intended cluster targets are:

- A local k3d cluster for desktop development, backed by the host's Docker engine.
- The QNAP Container Station K3s cluster for shared, always-on testing.

The Kubernetes nodes do not run inside this Dev Container. The container runs `kubectl`, Helm, and PowerShell 7 to manage the selected cluster.

## Included tools

- `kubectl`
- `helm`
- `pwsh`
- Java 21 + Maven
- Python 3
- Node.js 20
- Go
- PHP CLI
- MySQL client

## Open in container

1. Open `devops/zarf-testing` in VS Code.
2. Run **Dev Containers: Reopen in Container**.
3. Wait for the build to complete.

The host kubeconfig directory is mounted at `/home/vscode/.kube`. On macOS and Linux, the Dev Container uses `$HOME`; on Windows, it uses `$USERPROFILE`. The Dev Containers extension combines these variables so the same configuration works across hosts. Keep kubeconfig credentials private.

Ensure the host `.kube` directory exists before opening the Dev Container. Create it with `mkdir -p ~/.kube` on macOS/Linux, or `New-Item -ItemType Directory -Force "$HOME\.kube"` in PowerShell on Windows. The container can open before a cluster is configured once this directory exists.

To connect, make sure the desired local or QNAP context is present in the host kubeconfig, then select it:

```bash
kubectl config get-contexts
kubectl config use-context <context-name>
```

For QNAP access, ensure the kubeconfig server address is reachable from the client device; do not rely on a `localhost` address copied from the NAS.

## Verify cluster access from container

```bash
pwsh -NoProfile -ExecutionPolicy Bypass -File /workspaces/CodeLab-Hub/devops/zarf-testing/safe-k8s.ps1 status
```

On iPad, use a remote development connection to a machine running this Dev Container. iPadOS is a client here; it does not run the local Docker/k3d cluster.

## Recommended daily flow

```bash
pwsh -NoProfile -ExecutionPolicy Bypass -File /workspaces/CodeLab-Hub/devops/zarf-testing/safe-k8s.ps1 validate
pwsh -NoProfile -ExecutionPolicy Bypass -File /workspaces/CodeLab-Hub/devops/zarf-testing/safe-k8s.ps1 apply
```

Edit and commit files from the repository checkout in the Dev Container. The language launchers copy the selected language folder into its pod when opening a shell; this is a one-way sync, not a live mount. Deleted local files may remain in the pod until it is recreated, and pod edits are not copied back to the repository.

## Java quick run examples

```bash
pwsh -NoProfile -ExecutionPolicy Bypass -File /workspaces/CodeLab-Hub/devops/zarf-testing/launchers/java.ps1 -Mode add -Message "hello from devcontainer"
pwsh -NoProfile -ExecutionPolicy Bypass -File /workspaces/CodeLab-Hub/devops/zarf-testing/launchers/java.ps1 -Mode list
```

