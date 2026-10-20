# Duber workspace

This is the Git root for the Duber monorepo. The Flutter driver app is a
regular directory at `duber_client`; future projects such as `duber_server`
can be added alongside it and tracked directly by this repository.

## Clone the workspace

```powershell
git clone https://github.com/Jeffery18Quansah/duber-driver.git Duber
```

## Track changes

Run Git commands from this directory so changes to every Duber project are
tracked in the same repository:

```powershell
git status
git add duber_client duber_server
git status
git commit -m "Describe Duber changes"
git push
```

Do not run `git init` inside project directories. Use the root repository to
commit client, server, and other shared workspace changes together.
