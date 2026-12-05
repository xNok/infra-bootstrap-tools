# Boilerplates

Reusable [Gruntwork Boilerplate](https://github.com/gruntwork-io/boilerplate) templates for scaffolding new components in `infra-bootstrap-tools` and external projects.

Templates are version-tracked via Changesets (`infra-bootstrap-tools-boilerplates@*` tags), making them safe to pin as [Boilerplate Remote Templates](https://boilerplate.gruntwork.io/advanced/remote-templates/).

## Available Templates

| Template | Path | Variables | Description |
| :--- | :--- | :--- | :--- |
| **Ansible Role** | `.boilerplates/ansible-role` | `Name` (`string`) | Scaffolds a standard Ansible role (`assets/`, `defaults/`, `meta/`, `tasks/`, `package.json`) |
| **Docker Stack** | `.boilerplates/stack` | `Name` (`string`) | Scaffolds a Docker Compose stack (`README.md`, `<Name>.local.yaml`, `package.json`) |

## Usage

### Local Usage (from repository root)

```bash
# Scaffold a new Ansible role
boilerplate \
  --template-url .boilerplates/ansible-role \
  --output-folder ./ansible/roles \
  --var Name=my_new_role

# Scaffold a new Docker stack
boilerplate \
  --template-url .boilerplates/stack \
  --output-folder ./stacks \
  --var Name=my-new-stack
```

### Remote Templates Usage

Follows the [Gruntwork Boilerplate Remote Templates](https://boilerplate.gruntwork.io/advanced/remote-templates/) syntax (`<source>//<subdirectory>?ref=<tag-or-branch>`):

```bash
# Pinned to a versioned release tag (recommended)
boilerplate \
  --template-url "github.com/xNok/infra-bootstrap-tools//.boilerplates/ansible-role?ref=infra-bootstrap-tools-boilerplates@0.1.0" \
  --output-folder ./ansible/roles \
  --var Name=my_new_role

# Or tracking main
boilerplate \
  --template-url "github.com/xNok/infra-bootstrap-tools//.boilerplates/stack?ref=main" \
  --output-folder ./stacks \
  --var Name=my-new-stack
```

### Post-Generation Checklist

1. Add the newly generated package to the corresponding domain `package.json` `dependencies` (e.g., `ansible/package.json` or `stacks/package.json`) so Changesets cascades version bumps.
2. Run `yarn` if workspace metadata needs updating.
