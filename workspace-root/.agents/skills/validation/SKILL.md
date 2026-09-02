---
name: validate
description: Learn the proper way to validate your code changes by running tests and linting
---

# gc-scripts-hub

Use 8 parallel workers, and quiet mode:
`uvx tox -p 8 -q`

Run only the environment for the connector you touched:
`uvx tox -e kobotoolbox_responses`
