# Sabotage challenge: incident report

**Fault injected:** Manaan FastEthernet0/1 administratively shut down (`shutdown`), one of the faults listed in Phase 6. I had no partner for this session, so I injected it myself and then diagnosed it only from what the devices showed.

**Incident report (five sentences)**
1. **Symptom:** SITH-PC1 could no longer reach its gateway 192.168.50.1 (4/4 lost) or any Republic PC (10.10.10.11 timed out), while Republic-side traffic was unaffected.
2. **Observations:** `ipconfig` on SITH-PC1 still showed the correct 192.168.50.11 /24 with gateway 192.168.50.1, and `ping 192.168.50.12` to the other Sith PC succeeded 4/4, so the PC settings, cable and switch were fine and the problem was at the gateway.
3. **Root cause:** `show ip interface brief` on MANAAN-R1 showed FastEthernet0/1 `administratively down / down`: the Sith-facing interface had been shut down, so the Sith network had no gateway and its connected route disappeared.
4. **Change:** `configure terminal` → `interface FastEthernet0/1` → `no shutdown` → `end`, then `copy running-config startup-config`; the console logged `changed state to up` and `show ip interface brief` returned `up / up`.
5. **Verification:** SITH-PC1 then pinged 192.168.50.1 (3/4, the first packet spent on ARP) and 10.10.10.11 (4/4), confirming routing between Korriban and Coruscant was restored.

| Step | Evidence |
|---|---|
| Symptom from SITH-PC1 | `screenshots/sabotage_1_symptom_sith_pc1.jpg` |
| Router diagnosis, fix, verify, save | `screenshots/sabotage_2_router_diagnosis_and_fix.jpg` |
| Retest from SITH-PC1 | `screenshots/sabotage_3_verified_fixed.jpg` |

Troubleshooting order used: own config (`ipconfig`) → local peer → own gateway → remote host → the router (`show ip interface brief`). Each step rules out one layer before blaming the next.
