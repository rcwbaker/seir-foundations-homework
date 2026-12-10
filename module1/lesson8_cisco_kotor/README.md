# Lesson 8: KOTOR, the Republic, the Sith and the Neutral World (Packet Tracer)

Ronnie Baker · T1 CCNA (Balerica Cisco) · assigned Dec 7, 2026, due Dec 14 · Cisco Packet Tracer 9.0.1

Lab: [`class2/kotor_packet_tracer_lab.md`](https://github.com/BalericaAI/ciscoclass/blob/main/class2/kotor_packet_tracer_lab.md)

| File | What it is |
|---|---|
| [`addressing-plan.md`](addressing-plan.md) | Phase 0 plan and predictions, written before building |
| `KOTOR-MANAAN-ROUTING-WORKS.pkt` | Working baseline (Phases 1–6), no ACLs |
| `KOTOR-MANAAN-TREATY-ACL.pkt` | Optional security mission: same network with the Treaty ACLs applied |
| [`simulation-arp-mac-ip.md`](simulation-arp-mac-ip.md) | ARP / MAC / IP explanation from Simulation mode |
| [`incident-report.md`](incident-report.md) | Sabotage challenge: five-sentence incident report |
| [`subnet_check.py`](subnet_check.py) | Further challenge: Python `ipaddress` check of every host |
| `screenshots/` | Evidence below |

![Logical topology, all links up](screenshots/topology_logical_all_links_up.jpg)

## Build (Phase 1)

| Device | Model | Port | Connects to | Cable |
|---|---|---|---|---|
| MANAAN-R1 | 2811 | Fa0/0 | CORUSCANT-SW1 Fa0/1 | Copper straight-through |
| MANAAN-R1 | 2811 | Fa0/1 | KORRIBAN-SW1 Fa0/1 | Copper straight-through |
| REPUBLIC-PC1 | PC-PT | Fa0 | CORUSCANT-SW1 Fa0/2 | Copper straight-through |
| REPUBLIC-PC2 | PC-PT | Fa0 | CORUSCANT-SW1 Fa0/3 | Copper straight-through |
| SITH-PC1 | PC-PT | Fa0 | KORRIBAN-SW1 Fa0/2 | Copper straight-through |
| SITH-PC2 | PC-PT | Fa0 | KORRIBAN-SW1 Fa0/3 | Copper straight-through |

Switches are 2950-24. Every PC mask was typed in as `255.255.255.0`: Packet Tracer auto-fills `255.0.0.0` for a `10.x` address, which the lab warns against. `ipconfig` on REPUBLIC-PC1 confirms `/24`.

Physical view: PCs to the wiring closet, and the rack with MANAAN-R1 and both switches, every used port green.

![Rack](screenshots/physical_rack_all_ports_green.jpg)

## Evidence

| Checkpoint | Test | Result | Screenshot |
|---|---|---|---|
| A, before router config | REPUBLIC-PC1 → 10.10.10.12 | 4/4 replies | `checkpoint_A_local_vs_cross.jpg` |
| A | SITH-PC1 → 192.168.50.12 | 4/4 replies | `checkpoint_A_sith_local.jpg` |
| A | REPUBLIC-PC1 → 192.168.50.11 | Request timed out (no router yet, as predicted) | `checkpoint_A_local_vs_cross.jpg` |
| Router | `show ip interface brief`, `show ip route` | Fa0/0 10.10.10.1 up/up, Fa0/1 192.168.50.1 up/up; two `C` connected routes, no static routes | `router_show_ip_int_brief_and_route.jpg` |
| Switches | hostnames, port descriptions, `show mac-address-table`, saved | KORRIBAN-SW1 learned the router's MAC on Fa0/1. CORUSCANT-SW1's table was empty in that capture because its entries had aged out between tests | `coruscant_sw1_…`, `korriban_sw1_…` |
| B | REPUBLIC-PC1 → 10.10.10.1 | 4/4 | `checkpoint_B_C_republic_pc1.jpg` |
| B | SITH-PC1 → 192.168.50.1 | 4/4 | `checkpoint_B_C_sith_pc1.jpg` |
| C | REPUBLIC-PC1 → 192.168.50.11 / .12 | 3/4 each (first packet lost to ARP), then 4/4 on repeat | `checkpoint_B_C_republic_pc1.jpg`, `checkpoint_C_republic_tracert.jpg` |
| C | `tracert 192.168.50.11` | hop 1 10.10.10.1 (Manaan), hop 2 192.168.50.11 | `checkpoint_C_republic_tracert.jpg` |
| C | SITH-PC1 → 10.10.10.11 / .12, `tracert 10.10.10.11` | 4/4 and 3/4; hop 1 192.168.50.1, hop 2 10.10.10.11 | `checkpoint_B_C_sith_pc1.jpg` |
| Simulation | ARP then ICMP, PDU details at both switches | See [`simulation-arp-mac-ip.md`](simulation-arp-mac-ip.md) | `simulation_*.jpg` |
| Sabotage | Manaan Fa0/1 shut down → diagnosed → `no shutdown` → retested | See [`incident-report.md`](incident-report.md) | `sabotage_1/2/3_*.jpg` |

All three devices' running configs were saved with `copy running-config startup-config` (`[OK]`).

## Router configuration (MANAAN-R1)

```cisco
enable
configure terminal
hostname MANAAN-R1
interface FastEthernet0/0
 description TO_CORUSCANT_REPUBLIC_SWITCH
 ip address 10.10.10.1 255.255.255.0
 no shutdown
exit
interface FastEthernet0/1
 description TO_KORRIBAN_SITH_SWITCH
 ip address 192.168.50.1 255.255.255.0
 no shutdown
end
copy running-config startup-config
```

The switches only got a hostname and a description per port (`UPLINK_TO_MANAAN_FA0_0`, `REPUBLIC_PC1`, … / `UPLINK_TO_MANAAN_FA0_1`, `SITH_PC1`, `SITH_PC2`). No VLANs, trunks, SVIs, DHCP, OSPF or static routes, as the lab says.

## Optional security mission: the Treaty of Manaan (bonus)

ACLs from the lab, applied **inbound** on each router interface (`KOTOR-MANAAN-TREATY-ACL.pkt`):

```cisco
ip access-list extended REPUBLIC_BORDER
 deny ip 10.10.10.0 0.0.0.255 192.168.50.0 0.0.0.255
 permit ip any any
ip access-list extended SITH_BORDER
 deny ip 192.168.50.0 0.0.0.255 10.10.10.0 0.0.0.255
 permit ip any any
interface FastEthernet0/0
 ip access-group REPUBLIC_BORDER in
interface FastEthernet0/1
 ip access-group SITH_BORDER in
```

| Source | Destination | Expected | Result |
|---|---|---|---|
| REPUBLIC-PC1 | REPUBLIC-PC2 10.10.10.12 | PASS | ✅ 2/2 |
| SITH-PC1 | SITH-PC2 192.168.50.12 | PASS | ✅ 2/2 |
| REPUBLIC-PC1 | own gateway 10.10.10.1 | PASS | ✅ 2/2 |
| SITH-PC1 | own gateway 192.168.50.1 | PASS | ✅ 2/2 |
| REPUBLIC-PC1 | SITH-PC1 192.168.50.11 | BLOCKED | ✅ "Reply from 10.10.10.1: Destination host unreachable" |
| SITH-PC1 | REPUBLIC-PC1 10.10.10.11 | BLOCKED | ✅ "Reply from 192.168.50.1: Destination host unreachable" |

`show access-lists` afterwards: each `deny` line shows **2 matches**, the two blocked pings from each side (`acl_4_show_access_lists_match_counts.jpg`).

- `deny ip` blocks every IP protocol for that source/destination network pair.
- `0.0.0.255` is the wildcard mask for a /24: the first three octets must match, the last can be anything.
- `permit ip any any` is needed because every ACL ends with an implicit `deny any`; without it the router would drop all other traffic arriving on that interface, including pings to its own gateway address.
- `in` filters packets as they arrive on the interface, before the routing decision.

**Why two ACLs?** Each one only filters traffic entering its own interface. If `SITH_BORDER` were removed from Fa0/1, Sith → Republic packets would be routed again. Republic → Sith requests would still be blocked at Fa0/0, but a Sith-initiated ping would reach the Republic PC, and the Republic PC's reply would then be dropped inbound at Fa0/0. So the Sith would see time-outs rather than "unreachable" messages, and the isolation would be one-sided and confusing to troubleshoot.

## Answers to the lab questions

- **Why can two PCs on the same switch talk before the router works?** They're in the same /24, so each PC ARPs for the other directly and the switch forwards the frames by MAC address. No Layer 3 hop is involved.
- **Why does neither 2950 need an IP address to forward traffic?** A Layer 2 switch forwards frames using its MAC table. An IP address (on an SVI) is only for managing the switch remotely.
- **Why must the two router interfaces be in different subnets?** Each interface belongs to, and is the gateway for, a different connected network. IOS won't allow overlapping subnets on two interfaces, and routing between them only makes sense if they're distinct.
