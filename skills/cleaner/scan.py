#!/usr/bin/env python3
"""
Cross-platform disk space scanner & cleaner (macOS / Linux / Windows).
Default = read-only scan. Nothing is deleted unless --clean and --categories are both given.
"""
import argparse
import datetime
import os
import platform
import re
import shutil
import signal
import subprocess
import sys


def format_size(num_bytes: int) -> str:
    if num_bytes >= 1024 ** 3:
        return f"{num_bytes / (1024 ** 3):.1f} GB"
    if num_bytes >= 1024 ** 2:
        return f"{num_bytes / (1024 ** 2):.0f} MB"
    return f"{num_bytes / 1024:.0f} KB"


def get_size(path: str) -> int:
    if not path or not os.path.exists(path):
        return 0
    if os.path.isfile(path):
        try:
            return os.path.getsize(path)
        except OSError:
            return 0
    total = 0
    for root, _, files in os.walk(path, onerror=lambda _: None):
        for f in files:
            fp = os.path.join(root, f)
            try:
                if not os.path.islink(fp):
                    total += os.path.getsize(fp)
            except OSError:
                pass
    return total


def get_targets():
    home = os.path.expanduser("~")
    sysname = platform.system()
    targets = []
    if sysname == "Darwin":
        targets += [
            ("User caches", os.path.join(home, "Library", "Caches"), True, False),
            ("Xcode DerivedData", os.path.join(home, "Library", "Developer", "Xcode", "DerivedData"), True, False),
            ("Homebrew cache", os.path.join(home, "Library", "Caches", "Homebrew"), True, False),
            ("Trash", os.path.join(home, ".Trash"), True, False),
        ]
    elif sysname == "Linux":
        targets += [
            ("User cache", os.path.join(home, ".cache"), True, False),
            ("System tmp", "/var/tmp", True, True),
            ("Trash", os.path.join(home, ".local", "share", "Trash"), True, False),
        ]
    targets += [
        ("npm cache", os.path.join(home, ".npm"), True, False),
        ("pnpm store", os.path.join(home, ".local", "share", "pnpm", "store"), True, False),
        ("pip cache", os.path.join(home, ".cache", "pip"), True, False),
        ("uv cache", os.environ.get("UV_CACHE_DIR", os.path.join(home, ".cache", "uv")), True, False),
        ("Cargo cache", os.path.join(home, ".cargo", "registry", "cache"), True, False),
        ("Go module cache", os.path.join(home, "go", "pkg", "mod", "cache"), True, False),
        ("HuggingFace cache", os.path.join(home, ".cache", "huggingface"), True, False),
        ("Ollama models", os.path.join(home, ".ollama", "models"), False, False),
    ]
    return targets


def main():
    parser = argparse.ArgumentParser(description="Cross-platform disk scanner and cleaner")
    parser.add_argument("--clean", action="store_true", help="Actually delete confirmed categories")
    parser.add_argument("--categories", nargs="*", default=[], help="Category names to clean")
    parser.add_argument("--top-large", action="store_true", help="List top 15 largest files under $HOME")
    parser.add_argument("--min-mb", type=int, default=500, help="Minimum file size in MB for --top-large")
    parser.add_argument("--stale-projects", default="", help="Scan path for stale build artifacts")
    parser.add_argument("--stale-days", type=int, default=30, help="Age threshold in days for stale artifacts")
    parser.add_argument("--ghost-processes", action="store_true", help="List candidate dev/ghost processes (read-only)")
    parser.add_argument("--kill-pids", nargs="*", type=int, default=[], help="Terminate explicitly confirmed PIDs")
    args = parser.parse_args()

    if args.kill_pids:
        print("## Kill Ghost Processes")
        self_pids = {os.getpid(), os.getppid()}
        for pid in args.kill_pids:
            if pid in self_pids or pid <= 1:
                print(f"PID {pid}: REFUSED (protected/self process)")
                continue
            try:
                os.kill(pid, signal.SIGTERM)
                print(f"PID {pid}: sent SIGTERM")
            except ProcessLookupError:
                print(f"PID {pid}: not running, skipped")
            except PermissionError:
                print(f"PID {pid}: permission denied (needs elevated privileges)")
            except OSError as e:
                print(f"PID {pid}: failed ({e})")
        return

    home = os.path.expanduser("~")
    usage = shutil.disk_usage(home)
    print("## Disk")
    print(f"{home}  total {format_size(usage.total)}  free {format_size(usage.free)}  used {format_size(usage.used)}")

    rows = []
    for name, path, cleanable, admin in get_targets():
        sz = get_size(path)
        if sz > 0:
            rows.append((name, sz, path, cleanable, admin))

    if not args.clean:
        print("\n## Reclaimable")
        print("Category                | Size     | Mode      | Admin | Path")
        print("------------------------|----------|-----------|-------|-----")
        total = 0
        for name, sz, path, cleanable, admin in sorted(rows, key=lambda r: -r[1]):
            mode = "delete" if cleanable else "manual"
            adm = "yes" if admin else "no"
            print(f"{name:<23} | {format_size(sz):<8} | {mode:<9} | {adm:<5} | {path}")
            if cleanable:
                total += sz
        print(f"{'TOTAL (auto-cleanable)':<23} | {format_size(total):<8} |")

        if args.top_large:
            min_bytes = args.min_mb * 1024 * 1024
            large = []
            for root, _, files in os.walk(home, onerror=lambda _: None):
                for f in files:
                    fp = os.path.join(root, f)
                    try:
                        if not os.path.islink(fp):
                            sz = os.path.getsize(fp)
                            if sz >= min_bytes:
                                large.append((sz, fp))
                    except OSError:
                        pass
            print(f"\n## Top Large Files (>= {args.min_mb} MB in {home})")
            for sz, fp in sorted(large, key=lambda x: -x[0])[:15]:
                print(f"{format_size(sz):<9} | {fp}")

        if args.stale_projects and os.path.isdir(args.stale_projects):
            cutoff = datetime.datetime.now().timestamp() - (args.stale_days * 86400)
            targets = {"node_modules", "target", ".venv", "dist", ".next", "__pycache__"}
            print(f"\n## Stale Build Artifacts (> {args.stale_days} days old in {args.stale_projects})")
            stale_total = 0
            for root, dirs, _ in os.walk(args.stale_projects, onerror=lambda _: None):
                for d in list(dirs):
                    if d in targets:
                        dp = os.path.join(root, d)
                        dirs.remove(d)
                        try:
                            if os.path.getmtime(dp) < cutoff:
                                sz = get_size(dp)
                                if sz > 1024 * 1024:
                                    stale_total += sz
                                    dt = datetime.datetime.fromtimestamp(os.path.getmtime(dp)).strftime("%Y-%m-%d")
                                    print(f"{format_size(sz):<9} | {dt} | {dp}")
                        except OSError:
                            pass
            print(f"TOTAL stale artifacts: {format_size(stale_total)}")

        if args.ghost_processes and platform.system() != "Windows":
            print("\n## Ghost / Dev Processes (read-only)")
            dev_rx = re.compile(r"(node|python|python3|java|chrome|chromium|firefox|esbuild|cargo|rustc|go|ruby|php|uvicorn|vite)")
            self_pids = {str(os.getpid()), str(os.getppid())}
            out = subprocess.check_output(["ps", "-eo", "pid,rss,etime,comm,args"], text=True, stderr=subprocess.DEVNULL)
            for line in out.splitlines()[1:]:
                parts = line.strip().split(None, 4)
                if len(parts) < 4:
                    continue
                pid, rss_kb, etime, comm = parts[:4]
                cmd_args = parts[4] if len(parts) > 4 else comm
                if pid in self_pids or not dev_rx.search(comm):
                    continue
                print(f"{pid:<7} | {comm:<18} | {format_size(int(rss_kb) * 1024):<8} | {etime:<10} | {cmd_args[:80]}")

        print('\nNo files were deleted. To remove, re-run with: --clean --categories "npm cache" "pip cache"')
        return

    if not args.categories:
        print("Refusing to clean: pass --categories with the category names to remove.")
        sys.exit(2)

    row_map = {r[0]: r for r in rows}
    print("\n## Clean")
    for cat in args.categories:
        if cat not in row_map:
            print(f"{cat}: unknown or empty, skipped")
            continue
        _, before, path, cleanable, _ = row_map[cat]
        if not cleanable:
            print(f"{cat}: report-only, skipped (needs manual action)")
            continue
        for entry in os.listdir(path):
            if entry == "opencode":
                continue
            ep = os.path.join(path, entry)
            try:
                if os.path.isdir(ep) and not os.path.islink(ep):
                    shutil.rmtree(ep, ignore_errors=True)
                else:
                    os.remove(ep)
            except OSError:
                pass
        after = get_size(path)
        freed = max(0, before - after)
        print(f"{cat}: freed {format_size(freed)} ({format_size(after)} left)")


if __name__ == "__main__":
    main()
