---
title: "Boilerplate (Gruntwork)"
slug: boilerplate
weight: 3
---


[Gruntwork Boilerplate](https://github.com/gruntwork-io/boilerplate) is a tool that helps you create and manage reusable templates for your code and configuration. It allows you to define a template once and then generate new files or projects from it by filling in variables.

## Tutorial

Here's an example of how to use `boilerplate` to generate a new Ansible role from the template in this project:

```bash
# Run boilerplate from the repository root, pointing to the template and providing necessary variables
boilerplate \
  --template-url .boilerplates/ansible-role \
  --output-folder ./ansible/roles \
  --var Name=my_new_role
```

You can also consume the templates directly via [Gruntwork Boilerplate Remote Templates](https://boilerplate.gruntwork.io/advanced/remote-templates/):

```bash
boilerplate \
  --template-url "github.com/xNok/infra-bootstrap-tools//.boilerplates/ansible-role?ref=main" \
  --output-folder ./ansible/roles \
  --var Name=my_new_role
```

## Usage in this Project

This project uses Gruntwork Boilerplate to maintain consistency and speed up the creation of new components (Ansible roles and Docker stacks). See [`.boilerplates/README.md`](https://github.com/xNok/infra-bootstrap-tools/blob/main/.boilerplates/README.md) for all available templates.

*   **Ansible Role Template**: Located in `.boilerplates/ansible-role/`. Includes a standard directory structure, placeholder files, and `package.json` for Changesets tracking.
*   **Docker Stack Template**: Located in `.boilerplates/stack/`. Includes `README.md`, a local compose skeleton, and `package.json`.
*   **Generating New Components**: You can use the `boilerplate` CLI (installable via `./bin/bash/setup.sh boilerplate`) to scaffold a new role or stack.

This helps ensure that all Ansible roles follow a similar structure, making them easier to understand and maintain.
