# omarchy-nook

Your Raspberry Pi in the [Omarchy](https://omarchy.org) bar and menu: whether it
is reachable, how it is doing, and whether its drive is attached to this
machine — plus the mount, attach and eject actions, offered only when they make
sense.

It is the front end for [nook](https://github.com/achevalier-dev/nook), which is
the CLI and the Pi-side setup. Install that first; everything here runs it.

![the widget and its panel](demo/widget.gif)

*Recorded from the running shell. There is no Pi in the frame — the CLI behind
it is the demo harness in the nook repository, so the numbers are staged while
the widget, the panel and the state it reacts to are real. `demo/record.sh`
makes the recording; point it at a real nook and it records that instead.*

## In the bar

The drive glyph is bright when the nook answers and dimmed when it does not. It
turns amber when the CPU goes over the temperature you set.

- **Left click** opens the panel
- **Right click** attaches the drive, or ejects it if it is already here
- **Middle click** mounts the shared folder, or opens it if it is already mounted

The panel opens on the hostname, uptime and temperature, then disk use, load,
container count, and what the drive is doing — attached here, held by another
machine, or free. Below that are the actions that apply right now: it will not
offer **Eject** with nothing attached, and while another machine holds the drive
it says so instead of offering **Attach**.

With no nook adopted on this machine the panel says so and offers nothing that
cannot work.

## In the menu

`Super+Space` then type `nook`, or jump straight there:

```bash
omarchy menu summon nook
```

The rows follow the same rule. **Mount** appears only while the folder is
unmounted, **Open** and **Unmount** only while it is mounted, and every row
hides itself when the `nook` CLI is not installed. A **nook Unreachable** row
takes their place when the Pi is not answering, and it opens `nook doctor`.

![the panel](preview.png)

## Install

```bash
git clone https://github.com/achevalier-dev/omarchy-nook
cd omarchy-nook && ./install.sh
```

That installs the menu rows. Add the bar widget from the Omarchy plugin UI, or:

```bash
omarchy plugin clone io.github.achevalier-dev.nook
```

## Settings

| Setting | Default | What |
|---|---|---|
| Refresh interval | 60s | how often to ask the nook how it is doing |
| Temperature warning | 70°C | above this the glyph turns amber |

Each refresh is one `nook status --json` over the SSH connection `nook adopt`
already set up to persist, plus one local-only check. Nothing polls the network
without that connection being reused, which is why the interval can be this
short without the bar feeling heavy.

## License

MIT
