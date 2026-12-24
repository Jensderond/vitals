# Vitals

A system monitor that fits your screen, from a phone to a big terminal. It shows
which apps use the CPU and memory, and finds and stops programs you forgot about.
On a phone it works with touch and keeps working when the keyboard takes half the
screen. With more room it becomes a dashboard with graphs, disks, and network. It
runs on Linux and macOS and is written in
[Blood](https://github.com/anomalyco/blood).

```text
webserver             up 12d 0h  load 2.31
CPU ███████████▊░░░░░░░░░░░░░░░░░░░░░░ 35%
    █▄▃▂▂▂                         6 cores
MEM ██████████▎░░░░░░░░░░░░░░░░ 5.9G/15.6G
APP                            CPU▾   MEM
node x3                        164%   1.3G
postgres x3                     22%   726M
java                            16%   1.8G
redis-server                     3%   148M
dockerd                          2%    96M
nginx x2                         2%    46M
c:cpu m:mem a:age g:split q:quit
```

Tap an app, or press Enter, to see its processes:

```text
 ← Back  node
CPU ██████▎░░░░░░░░░░░░░░░░ 1.6 of 6 cores
MEM ██▎░░░░░░░░░░░░░░░░░░░░░░░░░ 1.3G (8%)
  CPU▾   MEM  PID        AGE
  124%   612M 2210        5h sleeping
  node /srv/shop/server.js
   31%   388M 2214        5h sleeping
  node /srv/shop/worker.js --queue mail
    9%   341M 2231       12d sleeping
  node /srv/shop/worker.js --queue images
```

## Installation

```bash
curl -fsSL https://github.com/Jensderond/vitals/releases/latest/download/install.sh | sh
```

This puts one file, `vitals`, in `~/.local/bin`. Delete that file to uninstall.
Set `VITALS_DIR` to install somewhere else.

It works on:

- **Linux** — any distribution on x86-64 or arm64, including Alpine and
  Raspberry Pi OS (64-bit)
- **macOS** — version 15 or newer on Apple Silicon

You can also get the files from the
[releases](https://github.com/Jensderond/vitals/releases). Apple hasn't notarized
the macOS version, so macOS can block it when you download it with a browser. The
command above doesn't have that problem.

### Updates

Vitals keeps itself up to date. When you open the live view, it asks GitHub for the
newest version, at most once an hour. It downloads a new version in the background
and says so on the screen, and you get it the next time you start Vitals.

Run `vitals --update` to update right away. Set the environment variable
`VITALS_NO_UPDATE=1` to turn off the automatic updates. A copy that you built from
source never updates itself.

## Usage

Open the live view, or print the top 10 and exit:

```bash
vitals
vitals --once
```

You can tap apps, column titles, and the bottom line, or use these keys:

| Key      | Action                                |
| -------- | ------------------------------------- |
| Up, Down | Select an app or a process            |
| Enter    | Open the details                      |
| Esc      | Go back                               |
| `c`, `m` | Sort by CPU or memory                 |
| `a`      | Sort by age, to find what you forgot  |
| `x`      | Stop the open process                 |
| `g`      | Group by app or list every process    |
| `d`      | Switch between dashboard and compact  |
| `q`      | Go back or quit                       |

### Use the dashboard

From 100 columns and 24 rows on, Vitals shows the dashboard: the CPU history and
every core at the top, memory, disks, and network at the left, and your apps at
the right. The details of an app open in the same place as the list, so the graphs
stay in view.

Press `d` for the compact view. This helps when your phone shows only the left
part of a terminal that was sized for a bigger screen, such as a shared tmux
session.

### Close what you forgot about

Press `a` to see how long your programs have been running, with the oldest first,
such as a dev server from last month. This list leaves out what you didn't start
yourself: system services, other users' processes and, on macOS, installed apps.

Open a process and press `x` to stop it. Vitals asks you to confirm with `y`, and
then asks the process to stop, so it can clean up. If it is still running a few
seconds later, you can force it. You can't stop processes of other users unless
you run Vitals as root.

### What the figures mean

A CPU figure of 100% is one full core, so an app can go above it. The memory of
an app counts what its processes share only once on Linux. On macOS, it adds up
the figures that Activity Monitor shows. For processes of other users, such as
`WindowServer`, those figures are up to 10 seconds old.

Network figures leave out containers and VPNs, because their traffic also goes
through a real network card. Disks leave out network drives.

## Building from source

You need [Blood](https://github.com/anomalyco/blood) 0.0.22 and a C compiler: the
Xcode Command Line Tools on macOS, or Clang 16 or newer on Linux.

```bash
git clone https://github.com/Jensderond/vitals.git
cd vitals
blood pkg fetch
blood build -o ./vitals
```

Check the code and run the tests after a change:

```bash
blood check
blood test
```

To release a version, change it in `package.blood` and `update.blood`, and push a
tag such as `v0.1.0` with the release notes as its message.

## License

[MIT](LICENSE)
