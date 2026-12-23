# `stickyring`

Android like sticky keys experience powered by `io_uring`.

Fast, small, around 20kB release binary, stack allocations only.

### Extra Features Roadmap

- [ ] Configurable touchpad safe zones: Top left and top right triangles.
- [x] Touchpad tap grace area: Grace circle's radius can now be set in millimeters.

## Getting Started

### Build from Source

```sh
nix build
sudo ./result/bin/stickyring config.ini
```

Unit tests are automatically run every rebuild.

### Configuration

See `config.ini` for a comprehensive list of all options.

Note: mentioning the `[touchpad]` section in the configuration automatically enables touchpad support.

### Systemd 

See example systemd service file in the `systemd/` directory.

### Contribution

Please follow the *unity build* style when adding new features, preferably to new C source files.
