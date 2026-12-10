# Phase 0: addressing plan and predictions (before building)

## 1. Who is where
- **Republic (Coruscant, 10.10.10.0/24):** REPUBLIC-PC1, REPUBLIC-PC2, behind CORUSCANT-SW1.
- **Sith (Korriban, 192.168.50.0/24):** SITH-PC1, SITH-PC2, behind KORRIBAN-SW1.
- **Manaan:** MANAAN-R1, the only device with a foot in both networks.

## 2. The two networks
| Network | Network ID | Mask | Usable hosts | Broadcast | Prefix |
|---|---|---|---|---|---|
| Coruscant / Republic | 10.10.10.0 | 255.255.255.0 | 10.10.10.1 – 10.10.10.254 (254) | 10.10.10.255 | /24 |
| Korriban / Sith | 192.168.50.0 | 255.255.255.0 | 192.168.50.1 – 192.168.50.254 (254) | 192.168.50.255 | /24 |

10.10.10.0/24 is one small slice of private 10.0.0.0/8, so the mask is 255.255.255.0, **not** the classful 255.0.0.0 (Packet Tracer auto-fills 255.0.0.0, so it has to be overwritten).

## 3. Addresses
| Device | Interface | IPv4 | Mask | Gateway | Why |
|---|---|---|---|---|---|
| MANAAN-R1 | Fa0/0 | 10.10.10.1 | 255.255.255.0 | n/a | First usable address = the Republic's gateway (convention: gateway gets .1) |
| MANAAN-R1 | Fa0/1 | 192.168.50.1 | 255.255.255.0 | n/a | First usable address = the Sith gateway |
| REPUBLIC-PC1 | Fa0 | 10.10.10.11 | 255.255.255.0 | 10.10.10.1 | Hosts start at .11, leaving .2–.10 for infrastructure |
| REPUBLIC-PC2 | Fa0 | 10.10.10.12 | 255.255.255.0 | 10.10.10.1 | |
| SITH-PC1 | Fa0 | 192.168.50.11 | 255.255.255.0 | 192.168.50.1 | |
| SITH-PC2 | Fa0 | 192.168.50.12 | 255.255.255.0 | 192.168.50.1 | |

The two router interfaces must be in **different** subnets because each one is attached to, and is the gateway for, a different network. If both were in the same subnet the router would have no reason (and IOS no permission) to route between them.

## 4. Default gateways
Republic PCs use 10.10.10.1, Sith PCs use 192.168.50.1: always the router address **on their own side**. A gateway must be inside the host's own subnet or the host can't ARP for it.

## 5. Who needs the router
- Without a router: PC1 ↔ PC2 inside the same faction (same subnet, same switch: Layer 2 only).
- Needs Layer 3 forwarding: anything Republic ↔ Sith (different subnets).

## 6. Predictions
| Test | Before router config | After router config | After Treaty ACL |
|---|---|---|---|
| Republic PC → Republic PC | ✅ works | ✅ works | ✅ works (never touches the router) |
| Republic PC → own gateway | ❌ (interface down) | ✅ | ✅ |
| Republic PC → Sith PC | ❌ time-out | ✅ (first ping may lose a packet to ARP) | ❌ blocked: "destination host unreachable" from Manaan |

Every prediction matched what happened (see README evidence table).
