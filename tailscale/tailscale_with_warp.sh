python3 - <<'PY'
import ipaddress
import json
import subprocess
import urllib.request

status = json.loads(subprocess.check_output(
    ["tailscale", "status", "--json"], text=True
))
peers = list((status.get("Peer") or {}).values())
nodes = [status.get("Self") or {}, *peers]
regions = {p.get("Relay") for p in nodes} - {None, ""}

with urllib.request.urlopen(
    "https://controlplane.tailscale.com/derpmap/default",
    timeout=20
) as response:
    derp = json.load(response)

selected = [
    r for r in derp["Regions"].values()
    if r["RegionCode"] in regions
]
if not selected:
    raise SystemExit("没有读到当前中继地区，请先确认 Tailscale 已恢复连接。")

routes = {
    "192.200.0.0/24",
    "2606:b740:49::/48",
    "199.165.136.0/24",
    "2606:b740:1::/48",
}

def add_ip(value):
    try:
        ip = ipaddress.ip_address(value)
    except ValueError:
        return
    if ip.is_global:
        routes.add(f"{ip}/{ip.max_prefixlen}")

for region in selected:
    for node in region["Nodes"]:
        for field in ("IPv4", "IPv6"):
            add_ip(node.get(field, ""))

for peer in peers:
    endpoints = (peer.get("Addrs") or []) + [peer.get("CurAddr") or ""]
    for endpoint in endpoints:
        if endpoint:
            add_ip(endpoint.rsplit(":", 1)[0].strip("[]"))

print("中继地区：", ", ".join(sorted(regions)), flush=True)
for route in sorted(routes):
    print("添加排除：", route, flush=True)
    subprocess.run(
        ["warp-cli", "tunnel", "ip", "add-range", route],
        check=True
    )
print("排除项添加完成。", flush=True)
PY
