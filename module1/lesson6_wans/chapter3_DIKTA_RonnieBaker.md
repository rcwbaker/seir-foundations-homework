# Lesson 6: Chapter 3 "Do I Know This Already?" Quiz

**Student:** Ronnie Baker  
**Assigned:** Balerica Cisco class, 2026-11-30 (video at 1:14:26)  
**Book:** *CCNA 200-301 Official Cert Guide, Volume 1* (Wendell Odom), Chapter 3, "Fundamentals of WANs and IP Routing"  
**Task:** Answer questions 1–7 and explain in my own words why each answer is correct.

1. Answer: D — E-line
E-line is not a common name for a serial link. Private line, point-to-point link, and leased circuit are all terms used to describe serial connections.
2. Answers: B and D
- B: R1 connects to a physical Ethernet link that goes to equipment at the WAN provider's location.
- D: The routers use Ethernet headers and trailers to send data between each other.
The connection uses Ethernet as its Layer 2 technology, even though it connects two locations over a WAN.
3. Answer: A
Router1 does not use the removed Ethernet header or trailer again. It removes them and puts a new PPP header around the packet before sending it over the serial connection.
4. Answer: C — Destination IP address
A router checks the destination IP address to determine where a packet needs to go. It then uses its routing table to find the appropriate path.
5. Answer: C
A computer sends packets to its default gateway when the destination IP address is on a different subnet. If the destination is on the same subnet, it can communicate directly instead.
6. Answers: A and C
- A: Routing protocols advertise known routes to neighboring routers.
- C: They allow routers to learn routes that neighboring routers advertise.
Basically, routing protocols help routers share information and learn how to reach different networks.
7. Answer: C — DNS
DNS allows a computer to get information from a DNS server to translate domain names into IP addresses. For example, it helps a computer find the IP address associated with google.com.
