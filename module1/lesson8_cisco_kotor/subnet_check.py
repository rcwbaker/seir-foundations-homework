"""Further challenge: confirm every KOTOR host sits in its faction's subnet and uses a gateway inside it."""
import ipaddress

NETS = {"Republic": ipaddress.ip_network("10.10.10.0/24"), "Sith": ipaddress.ip_network("192.168.50.0/24")}
HOSTS = [  # name, faction, ip, gateway
    ("REPUBLIC-PC1", "Republic", "10.10.10.11", "10.10.10.1"),
    ("REPUBLIC-PC2", "Republic", "10.10.10.12", "10.10.10.1"),
    ("SITH-PC1", "Sith", "192.168.50.11", "192.168.50.1"),
    ("SITH-PC2", "Sith", "192.168.50.12", "192.168.50.1"),
]

ok = True
for name, faction, ip, gw in HOSTS:
    net, ip, gw = NETS[faction], ipaddress.ip_address(ip), ipaddress.ip_address(gw)
    good = ip in net and gw in net and ip not in (net.network_address, net.broadcast_address)
    ok &= good
    print(f"{name:13} {str(ip):15} in {net}: {'PASS' if good else 'FAIL'} (gateway {gw})")
print("All hosts valid" if ok else "Problems found")
