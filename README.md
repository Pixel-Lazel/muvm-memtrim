# muvm-memtrim

A small helper for [Asahi Linux](https://asahilinux.org) that makes the [muvm](https://github.com/AsahiLinux/muvm) VM give unused memory back to the host.

> **Note:** This is an unofficial personal project. It is not affiliated with or endorsed by the Asahi Linux project, so please don't report problems with it there.

## The problem

On Asahi Linux, x86 programs like Steam run inside muvm, a small virtual machine. Over time, the VM can take up far more memory on the host than the guest actually uses. On a 16 GB MacBook this can fill RAM and swap until apps crash or the system freezes.

Part of the reason: the guest only returns free memory to the host in blocks of 2 MiB or more (`page_reporting_order` = 9). When the guest's memory is fragmented, a lot of free memory sits in smaller blocks and stays stuck on the host. In my tests, lowering the order to 4 (64 KiB blocks) returned about 0.6 GB within a minute.

A second reason: the guest keeps its file cache as long as it has free memory itself. It doesn't notice when the host runs low. muvm-memtrim can drop that cache when the host gets tight.

## What it does

- **`muvm-memtrim status`** shows how much memory the VM takes on the host and how much the guest actually uses.
- **`muvm-memtrim apply`** lowers the guest's `page_reporting_order` right now.
- **`muvm-memtrim trim`** drops the guest's file cache right now and shows how much memory came back.
- **`muvm-memtrim daemon`** runs in the background. It applies the setting to every new VM and drops the guest cache automatically when the host runs low on memory and the guest holds enough cache for it to be worth it.

Example:

```
$ muvm-memtrim status
VM process:      PID 606604
VM on host:      3.18 GiB (RAM 3.18 GiB, swap 0.00 GiB)
Guest uses:      2.71 GiB of 11.84 GiB
Guest cache:     0.36 GiB
Difference:      0.47 GiB (includes ~0.3 GiB normal overhead)
Reporting order: 4 (free blocks from 64 KiB up are returned)
Host available:  1.32 GiB
```

## Installation

Requires Fedora Asahi Remix with muvm.

```
git clone https://github.com/Pixel-Lazel/muvm-memtrim.git
cd muvm-memtrim
./install.sh
```

This puts the script in `~/.local/bin`, creates a settings file in `~/.config/muvm-memtrim.conf` and starts the background service for your user. No root needed.

Check that the service is running:

```
systemctl --user status muvm-memtrim
journalctl --user -u muvm-memtrim -f
```

To remove it again: `./uninstall.sh`

## Settings

Edit `~/.config/muvm-memtrim.conf`, then run `systemctl --user restart muvm-memtrim`.

| Setting | Default | Meaning |
|---|---|---|
| `ORDER` | 4 | Smallest free block returned to the host: 2 = 16 KiB, 4 = 64 KiB, 9 = 2 MiB (kernel default) |
| `TRIM` | 1 | Drop guest caches when the host runs low (1 = on, 0 = off) |
| `MIN_AVAILABLE_MB` | 1500 | Below this much available host memory, the host counts as low |
| `MIN_CACHE_MB` | 500 | Only trim automatically if the guest caches at least this much (MiB) |
| `COOLDOWN` | 300 | Minimum seconds between two automatic trims |
| `INTERVAL` | 10 | Seconds between checks |

## Good to know

- **It doesn't fix the root cause.** It only helps the VM give back memory it doesn't need. Fully quitting Steam (and with it muvm) still frees everything.
- **Lower `ORDER` values have a cost.** The guest sends more, smaller reports to the host. I didn't notice any slowdown, but I can't rule it out for every workload.
- **Dropping the cache has a cost.** Afterwards, the guest has to read files from disk again, so things may be slightly slower for a moment.
- **It only talks to a VM that's already running.** Before each command it checks that the VM is there, because calling muvm without a running VM would start a new one. There is a tiny window in which the VM could stop right after that check; in that case muvm briefly starts a new VM, runs one harmless command and exits.
- **Settings don't survive the VM.** When muvm restarts, the guest starts with the kernel default again. The background service notices that and applies the setting again.

##
> **AI disclosure:** This tool was written with the help of an AI assistant (Claude by Anthropic). I reviewed it and take responsibility for it.

## License

MIT, see [LICENSE](LICENSE).
