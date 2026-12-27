# npm-maintenance

A Homebrew-style Makefile wrapper for maintaining global npm packages, caches, and diagnostics.

It manages your machine's **global** npm environment — installed packages, caches, and npx installs. It is not tied to any one project.

## Requirements

- Node.js
- npm

## Usage

Run any target with `make <target>`:

```sh
make info            # show Node, npm, and global paths
make list            # list globally installed packages
make install PKG=... # install a global package
```

Run `make help` for the full list of targets.

## Targets

| Target            | Description                                              |
| ---------------- | ---------------------------------------------------------- |
| `help`           | Show this help                                           |
| `info`           | Show Node, npm, and global package paths                   |
| `list`           | List globally installed packages                           |
| `outdated`       | List available global updates                             |
| `install PKG=…`  | Install a global package                                  |
| `uninstall PKG=…`| Uninstall a global package (`remove` is an alias)           |
| `upgrade`        | Upgrade all global packages, or `PKG` to its latest release   |
| `doctor`         | Run npm diagnostics                                        |
| `cache-verify`   | Verify and garbage-collect npm cache data                   |
| `cleanup`        | Remove npx installs and clean the npm cache (`clean` alias)  |
| `maintenance`    | Run doctor, upgrade, cache-verify, and outdated checks        |
| `nuke-list`      | Preview global packages that `nuke` would remove              |
| `nuke`           | Uninstall every global except npm, then clear caches           |

## Safety

`nuke`, `cleanup`, and `maintenance` are destructive. Before running `nuke`, preview what it would remove with `make nuke-list`.

## License

[MIT](LICENSE)
