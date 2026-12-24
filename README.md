# Vitals

A system monitor for small terminals, made for checking a machine from your
phone. It shows which apps use the CPU and memory, and finds and stops programs
you forgot about. It works with touch and keeps working when the keyboard takes
half the screen. It runs on Linux and macOS and is written in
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

You need one of these systems, with a C compiler for the last step of the build:

- **Linux** — x86-64 or arm64, with Clang 16 or newer (`sudo apt install clang`)
- **macOS** — Version 15 or newer on Apple Silicon, with the Xcode Command Line
  Tools (`xcode-select --install`)

Install Blood:

```bash
curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh
sh install.sh
export PATH="$HOME/.blood/bin:$PATH"
```

Build Vitals and put it on your `PATH`:

```bash
git clone https://github.com/Jensderond/vitals.git
cd vitals
blood pkg fetch
blood build -o ./vitals
mkdir -p ~/.local/bin
ln -s "$PWD/vitals" ~/.local/bin/vitals
```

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
| `q`      | Go back or quit                       |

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

Check the code and run the tests after a change:

```bash
blood check
blood test
```
