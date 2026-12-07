# Lesson 5 — Cisco Packet Tracer: My Home Network

**Student:** Ronnie Baker  
**Assigned:** Balerica Cisco class, 2026-11-23  
**Task:** Build a network diagram of my home network in Cisco Packet Tracer, with every device.

![Packet Tracer topology](home_network_pt_topology.jpg)

*Updated 2026-12-07: added the cable modem, iPhone and TV, renamed the router, and added notes.*

![Home network diagram](home_network_diagram.png)

## Detailed map: floor plan, every device, ISP path (2026-12-07)

![Detailed home network map](home_network_detailed.png)

Source: [`home_network_detailed.html`](home_network_detailed.html), rendered with headless Chrome.

- **Router:** Medialink MLWR-AC1200R, identified from its login page title.
- **ISP:** Spectrum (Charter). Traceroute hop 2 is 172.100.100.1 (Charter RRNY) and hop 3 is 38.124.33.1 (Cogent). The modem doesn't appear as a hop, which fits a cable modem in bridge mode.
- **Cable modem:** assumed, not confirmed. Check the model on its label.
- **iPhone and smart TV / streaming stick:** both are in the household but were off the network during the 2026-12-07 scan, which found only the router and the MacBook.
- **Layout:** 1-bedroom apartment. Room positions are approximate.

## Device inventory

Discovered 2026-11-26 from my MacBook: default route, an ARP ping sweep of 192.168.8.0/24, the Wi-Fi interface, and Bluetooth. Chewbacca is a member of my household, per the assignment, and has one device: his laptop.

| Device | Connection | IP | Packet Tracer device |
|---|---|---|---|
| ISP / Internet | WAN uplink | public (ISP-assigned) | Cloud-PT |
| Spectrum cable modem (assumed) | coax in, Ethernet out | bridge, no LAN IP | Cable-Modem-PT |
| Home router / Wi-Fi AP: Medialink MLWR-AC1200R | gateway, DHCP server | 192.168.8.1 | HomeRouter-PT-AC |
| MacBook Air (M1) | Wi-Fi 5 GHz, ch 40, 802.11ac, WPA2 | DHCP: 192.168.8.176 on 11-26, 192.168.8.198 on 12-07 | Laptop-PT with a wireless NIC |
| iPhone | Wi-Fi | DHCP (off-network during scan) | Smartphone-PT on the router's Wi-Fi |
| Smart TV / streaming stick | Wi-Fi | DHCP (off-network during scan) | TV-PT, placed but not linked (TV-PT has no Wi-Fi card); noted on the topology |
| AirPods | Bluetooth to the MacBook | — | not modeled in PT (Bluetooth); text note on the topology |
| **Chewbacca's Laptop** (household member Chewbacca) | Wi-Fi, WPA2 | DHCP | Laptop-PT with a wireless NIC |

## Packet Tracer build (done 2026-11-27, Chewbacca's laptop added 2026-12-01, modem/iPhone/TV added 2026-12-07)

| PT device | Name | Settings |
|---|---|---|
| Cloud-PT | Cloud0 (Internet / ISP, Spectrum) | coaxial cable → Cable Modem0 |
| Cable-Modem-PT | Cable Modem0 | coax from Cloud0; copper straight-through → router **Internet** port |
| HomeRouter-PT-AC | Medialink-MLWR-AC1200R | LAN IP **192.168.8.1/24**, DHCP server on (192.168.8.100–149) |
| Laptop-PT | MacBook-Air | wired NIC swapped for a **WPC300N** wireless card, joined the router's Wi-Fi, IP by DHCP → **192.168.8.100**, gateway 192.168.8.1 |
| Smartphone-PT | iPhone | joined the router's Wi-Fi |
| TV-PT | Living-Room-TV | placed only; TV-PT has no wireless option in PT |
| Note | ISP / AirPods / TV | "ISP: Spectrum (Charter), coax to modem", "AirPods: Bluetooth to MacBook-Air", TV Wi-Fi limitation |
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
| [`home_network_pt_topology.jpg`](home_network_pt_topology.jpg) | Done: current PT topology screenshot (2026-12-07) |
| [`home_network_pt.png`](home_network_pt.png) | Earlier topology screenshot (2026-12-01) |
| [`ping_test.png`](ping_test.png) | Done |
| [`home_network_diagram.png`](home_network_diagram.png) | Done |
| [`home_network_detailed.png`](home_network_detailed.png) | Done: floor plan, all devices, IP table, ISP path |
| [`home_network_detailed.html`](home_network_detailed.html) | Source for the detailed map |
| [`packet_tracer_certificate.pdf`](packet_tracer_certificate.pdf) | Done: NetAcad certificate, 2026-12-01 |
