# Lesson 5 — Cisco Packet Tracer: My Home Network

**Student:** Ronnie Baker  
**Assigned:** Balerica Cisco class, 2026-11-23  
**Task:** Build a network diagram of my home network in Cisco Packet Tracer, with every device.

![Home network diagram](home_network_diagram.png)

## Device inventory

Discovered 2026-11-26 from my MacBook: default route, an ARP ping sweep of 192.168.8.0/24, the Wi-Fi interface, and Bluetooth. Confirmed complete: this is every device on my home network.

| Device | Connection | IP | Packet Tracer device |
|---|---|---|---|
| ISP / Internet | WAN uplink | public (ISP-assigned) | Cloud-PT |
| Home router / Wi-Fi AP | gateway, DHCP server | 192.168.8.1 | HomeRouter-PT-AC |
| MacBook Air (M1) | Wi-Fi 5 GHz, ch 40, 802.11ac, WPA2 | 192.168.8.176 (DHCP) | Laptop-PT with a wireless NIC |
| AirPods | Bluetooth to the MacBook | — | not modeled in PT (Bluetooth); noted on the diagram |

## Packet Tracer build steps

1. **Network Devices → Wireless Devices → HomeRouter-PT-AC**: drag it to the workspace and rename it `Home-Router`.
   - GUI tab → LAN IP `192.168.8.1`, mask `255.255.255.0`, DHCP on (start `192.168.8.100`).
   - Wireless tab → 5 GHz SSID `Home-WiFi`, WPA2-PSK.
2. **Network Devices → WAN Emulation → Cloud-PT**: rename it `Internet`. Connect the Copper Straight-Through cable from the cloud's Ethernet port to the router's **Internet** port.
3. **End Devices → Laptop-PT**: rename it `MacBook-Air`.
   - Physical tab → power off, swap the NIC for **WPC300N** (or the AC wireless module), power on.
   - Desktop → PC Wireless → connect to `Home-WiFi`. IP Configuration → DHCP; it should get a 192.168.8.x address.
4. Add a **Note** for "AirPods — Bluetooth to MacBook".
5. Test: from MacBook-Air → Desktop → Command Prompt → `ping 192.168.8.1`.
6. Save as `home_network_RonnieBaker.pkt` in this folder. Add a screenshot `home_network_pt.png`.

## Files

| File | Status |
|---|---|
| `home_network_diagram.png` | Done |
| `home_network_RonnieBaker.pkt` | TBD (build in Packet Tracer) |
| `home_network_pt.png` | TBD |
