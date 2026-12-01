# Lesson 5 — Cisco Packet Tracer: My Home Network

**Student:** Ronnie Baker  
**Assigned:** Balerica Cisco class, 2026-11-23  
**Task:** Build a network diagram of my home network in Cisco Packet Tracer, with every device.

![Packet Tracer topology](home_network_pt.png)

![Home network diagram](home_network_diagram.png)

## Device inventory

Discovered 2026-11-26 from my MacBook: default route, an ARP ping sweep of 192.168.8.0/24, the Wi-Fi interface, and Bluetooth. Chewbacca is a member of my household, per the assignment, and has one device: his laptop.

| Device | Connection | IP | Packet Tracer device |
|---|---|---|---|
| ISP / Internet | WAN uplink | public (ISP-assigned) | Cloud-PT |
| Home router / Wi-Fi AP | gateway, DHCP server | 192.168.8.1 | HomeRouter-PT-AC |
| MacBook Air (M1) | Wi-Fi 5 GHz, ch 40, 802.11ac, WPA2 | 192.168.8.176 (DHCP) | Laptop-PT with a wireless NIC |
| AirPods | Bluetooth to the MacBook | — | not modeled in PT (Bluetooth); noted on the diagram |
| **Chewbacca's Laptop** (household member Chewbacca) | Wi-Fi, WPA2 | DHCP | Laptop-PT with a wireless NIC |

## Packet Tracer build (done 2026-11-27, Chewbacca's laptop added 2026-12-01)

| PT device | Name | Settings |
|---|---|---|
| Cloud-PT | Cloud0 (Internet / ISP) | Ethernet6 → router **Internet** port, copper straight-through |
| HomeRouter-PT-AC | Wireless Router0 | LAN IP **192.168.8.1/24**, DHCP server on (192.168.8.100–149) |
| Laptop-PT | MacBook-Air | wired NIC swapped for a **WPC300N** wireless card, joined the router's Wi-Fi, IP by DHCP → **192.168.8.100**, gateway 192.168.8.1 |
| Laptop-PT | Chewbacca-Laptop | Chewbacca's device. **WPC300N** wireless card on the router's Wi-Fi, IP by DHCP → **192.168.8.101**, gateway 192.168.8.1 |

**Test:** `ping 192.168.8.1` from MacBook-Air: 4 sent, 4 received, 0% loss ([`ping_test.png`](ping_test.png)).

In real life the MacBook has 192.168.8.176 on 5 GHz. In PT it gets the first DHCP address, .100, on the WPC300N's 2.4 GHz radio. AirPods are Bluetooth-only and aren't on the IP network, so they are shown only on the diagram.

## NetAcad course: Getting Started with Cisco Packet Tracer

Completed 2026-12-01 (2 hours), as assigned in Week 3.

![Packet Tracer certificate](packet_tracer_certificate.png)

## Files

| File | Status |
|---|---|
| [`home_network_RonnieBaker.pkt`](home_network_RonnieBaker.pkt) | Done |
| [`home_network_pt.png`](home_network_pt.png) | Done: PT topology screenshot |
| [`ping_test.png`](ping_test.png) | Done |
| [`home_network_diagram.png`](home_network_diagram.png) | Done |
| [`packet_tracer_certificate.pdf`](packet_tracer_certificate.pdf) | Done: NetAcad certificate, 2026-12-01 |
