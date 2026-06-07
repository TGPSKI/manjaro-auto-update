# Contributing

Keep changes small and auditable. This repo installs root-owned systemd units,
so changes should include local validation and clear operational notes.

Before opening a pull request, run:

```bash
make doctor
```

When changing service or timer behavior, update `docs/operations.md` and include
the expected install, enable, disable, and rollback behavior.
