# Duber workspace

This repository is the workspace root for the Duber projects. The Flutter
driver app lives in the `duber_client` Git submodule; future projects such as
`duber_server` can be added as regular directories and tracked by this root
repository.

## Clone the workspace

```powershell
git clone --recurse-submodules <Duber-workspace-repository-url>
```

If the workspace was cloned without submodules:

```powershell
git submodule update --init --recursive
```

## Track changes

From this directory, add and commit new sibling projects normally:

```powershell
git add duber_server
git status
git commit -m "Add Duber server"
```

The driver app retains its own Git history and remote. Make and commit driver
app changes inside `duber_client`; then return here and commit the updated
submodule pointer if the workspace should reference that client revision:

```powershell
Set-Location duber_client
git status
git add .
git commit -m "Describe driver app change"
Set-Location ..
git add duber_client
git commit -m "Update driver app reference"
```

The workspace repository currently has no remote configured. After creating a
remote for the Duber workspace, connect it from this directory with:

```powershell
git remote add origin <Duber-workspace-repository-url>
```
