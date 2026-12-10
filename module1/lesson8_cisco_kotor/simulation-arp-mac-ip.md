# Simulation mode: ARP, MAC and IP across Manaan

Test: in Simulation mode, I cleared REPUBLIC-PC1's ARP cache (`arp -d`) and sent one ping to SITH-PC1 (`ping -n 1 192.168.50.11`), then stepped through the events.

![Event list](screenshots/simulation_arp_then_icmp_event_list.jpg)

**What happened, in order**
1. REPUBLIC-PC1 saw that 192.168.50.11 is **not** in its own /24, so it needed its **default gateway's** MAC, not SITH-PC1's. It broadcast an **ARP** request for 10.10.10.1.
2. CORUSCANT-SW1 flooded the broadcast to every other port (MANAAN-R1 and REPUBLIC-PC2). Only Manaan answered; the ARP reply came back unicast.
3. The **ICMP** echo request then went PC1 → CORUSCANT-SW1 → MANAAN-R1 → KORRIBAN-SW1 → SITH-PC1, and the reply came back the same way. Manaan didn't need to ARP on the Sith side because it already had SITH-PC1 in its ARP cache from earlier pings.

**The same packet on each side of the router**

| Where | Source MAC | Destination MAC | Source IP | Destination IP |
|---|---|---|---|---|
| Republic side (at CORUSCANT-SW1) | 0060.2FC4.BC7B (REPUBLIC-PC1) | 000B.BE4B.2601 (MANAAN-R1 Fa0/0) | 10.10.10.11 | 192.168.50.11 |
| Sith side (at KORRIBAN-SW1) | 000B.BE4B.2602 (MANAAN-R1 Fa0/1) | 0001.6432.C621 (SITH-PC1) | 10.10.10.11 | 192.168.50.11 |

![Republic side](screenshots/simulation_pdu_coruscant_side_original_macs.jpg) ![Sith side](screenshots/simulation_pdu_korriban_side_mac_rewritten.jpg)

**Answers**
1. **Does the source IP change at Manaan?** No. 10.10.10.11 → 192.168.50.11 end to end (no NAT in this lab).
2. **Does the Layer 2 destination MAC change across the router?** Yes. The router strips the incoming frame and builds a new one on the outgoing link, with its own Fa0/1 MAC as source and SITH-PC1's MAC as destination.
3. **What must the Republic PC know to reach another subnet?** Its default gateway's IP (configured) and that gateway's MAC (learned by ARP). It never learns the remote PC's MAC.
4. **Why does the router need two interface addresses?** It is a member of two separate networks and must be reachable as the gateway inside each one.

Side observation: KORRIBAN-SW1 sent the ICMP out **both** Fa0/2 and Fa0/3. Its MAC table entry for SITH-PC1 had aged out, so it flooded the unknown unicast frame, and only SITH-PC1 (the owner of the destination MAC) processed it.
