# sh.rproxy-conns

A lightweight Bash utility that inspects live TCP connections passing through an Apache reverse proxy using `ss`. 
It defaults to ports `80`, `7777`, `8888`, and `21`, and 
supports total counts, per-port breakdowns, top remote peer IP rankings, full socket listings, custom port lists, and live watch mode.

## What It Is Used For

- **Live capacity checks:** Quickly count established sockets on proxy ports during traffic spikes.
- **Port distribution:** Spot whether traffic is concentrated on `80`, `7777`, `8888`, or `21`. (Change code to configure this list of ports)
- **Client & peer triage:** Identify top remote IP addresses holding connections open.
- **Proxy vs. daemon verification:** Pair `-l` (`ss -tnp`) with `sudo` to confirm which process owns each socket (useful for distinguishing HTTP/HTTPS proxy legs from FTP on port `21`).
- **Continuous monitoring:** Watch connection counts change in real time without writing a `watch` command by hand.

## Requirements

- Linux with `iproute2` (`ss`)
- Standard POSIX/GNU utilities: `bash` (4+), `awk`, `sed`, `sort`, `uniq`, `wc`, `tail`, `date`, `clear`
- `sudo` or `CAP_NET_ADMIN` if you want reliable process/PID resolution (`-l` / `--list`)

## Installation

Save the script as `sh.rproxy-conns` and make it executable:

```bash
chmod +x sh.rproxy-conns
