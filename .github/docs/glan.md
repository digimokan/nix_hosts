# GLAN

## Switches And Hosts

* [`swsv`](./swsv.md): main server rack switch (TODO: upgrade/document).
    * [`rtg1`](./rtg.md): high-reliability router (TODO: deploy - currently OPNsense).
    * [`rtg2`](./rtg.md): high-reliability router (TODO: deploy - currently OPNsense).
    * [`nas`](./nas.md): main NAS.
    * [`tm2`](./tm2.md): test user machine.
    * [`vs1`](./vs1.md): services and hypervisor server.
    * [`pikvm`](./pikvm.md): PiKVM devices.
    * [`swfr`](./swfr.md): front room switch (TODO: upgrade/document).
        * [Brother MFC-L3780CDW Color Laser Printer-Scanner](https://www.amazon.com/dp/B0CFCW8PGV)
    * [`swut`](./swut.md): utility room switch (TODO: upgrade/document).
        * [`swwk`](./swwk.md): work area switch (TODO: upgrade/document).
            * [`grig`](./grig.md): `digimokan` desktop (TODO: future).
            * [`tm1`](./tm1.md): test user machine (inop).
        * [`swlv`](./swlv.md): living room switch (TODO: future).
            * [`mcg1`](./mcg1.md): media center (TODO: future).
            * Roku.
        * [`swbd`](./swbd.md): bedroom switch (TODO: future).
            * [`mcg2`](./mcg2.md): media center (TODO: future).
        * [`gwap`](./gwap.md): wireless access point (TODO: document).
            * [`romr`](./romr.md): `digimokan` laptop (TODO: future).

## Rack Slots (Top To Bottom)

26. Empty.
24-25. 6-inch Shelf
    * [ISP RJ45 Input Selector](https://www.amazon.com/dp/B00EBSR7CQ)
        * In selection from Cable ISP Modem or LTE ISP Modem.
        * Out to WAN RJ45 Input Selector.
    * [Arris Surfboard 6183 Cable ISP Modem](https://www.amazon.com/dp/B00MA5U1FW)
    * [Netgear LB1120 LTE ISP Modem](https://www.amazon.com/dp/B01N5ASNTE)
    * [POE 5-Port TP-Link SG1005P POE Switch](https://www.amazon.com/TP-Link-Compliant-Shielded-Optimization-TL-SG1005P)
        * TODO: unused, remove.
23. [AC Infinity Controller 12 Fan Controller](https://www.amazon.com/dp/B0797QK7JW)
    * Connected to two [AC Infinity Roof Fans](https://www.amazon.com/dp/B07FQLHCXL)
    * Fan Mode Setting: fixed speed 2.
22. 6-inch Shelf
    * [WAN RJ45 Input Selector](https://www.amazon.com/dp/B00E77TS2S)
        * In from ISP RJ45 Input Selector.
        * Out selection to `rtg1` WAN input or `rtg2` WAN input.
    * `rtg1`.
    * `rtg2`.
20-21. 6-inch Shelf: `pikvm` devices.
19. `swsv`.
18. 6-inch Shelf: `tm2`.
17. Empty.
16. Empty.
15. Empty.
13-14. Two legacy game consoles.
11-12. One large legacy game console.
6-10. 10-inch Shelf: `nas`.
4-5. `vs1` with supporting aft Straight Shelf.
3. [PDU A: Pyle PDBC70 9-Port Power Strip](https://www.amazon.com/Pyle-Expander-Switches-individual-illuminated/dp/B0HNRTF69X)
    * Cable Modem, `rtg1`, `swsv`, Fan Controller, HDMI Switcher, Game Console,
      PiKVM, `tm2`.
2. [PDU B: Pyle PDBC70 9-Port Power Strip](https://www.amazon.com/Pyle-Expander-Switches-individual-illuminated/dp/B0HNRTF69X)
    * LTE Modem, `rtg2`, POE Switch, `nas`, Game Console, Game Console, `vs1`.
1. Empty (_must be empty_ to fit power cords underneath).

## Rack Support Equipment

* [Tripp Lite 26U Glass-Door Rack](https://www.amazon.com/dp/B018LWT8CO)
* [Wheeled Appliance Base](https://www.amazon.com/dp/B0C64T6NLT)
* [Vinyl Soundproofing](https://www.amazon.com/dp/B088VGWT2B) for side vents,
  aft vents, top-front and top-bottom vents.
* [Weatherseal Soundproofing](https://www.amazon.com/dp/B09SVXPLC3) for sealing
  front door.
* [Top Brush Cable Through-Plate](https://www.amazon.com/dp/B00AO1W2J2) to wall
  outlet power, `swfr`, `swut`.
* [24-Port Trendnet Keystone Patch Panel](https://www.amazon.com/dp/B07M5QBPN8)
  installed on aft rack posts, for bridging connections between Through-Plate
  and rack components.
* [AC Infinity 6-Inch Cantilever Shelf](https://www.amazon.com/dp/B07739BDK7)
* [AC Infinity 10-Inch Cantilever Shelf](https://www.amazon.com/dp/B01C9KYUG8)
* [Navepoint 6-Inch Straight Shelf](https://www.amazon.com/dp/B0794LYRYS)

## Switch VLAN Colors

| Code  | Type                | VLANs      | Color                 |
| :---  | :---                | :---       | :---                  |
| `TK`  | Tagged Trunk        | 10, 20     | white/gray            |
| `TKM` | Tagged Trunk + Mgmt | 10, 20, 99 | white/gray + red-dots |
| `US`  | Untagged Trusted    | 10         | blue                  |
| `UG`  | Untagged Guest      | 20         | green                 |
| `UM`  | Untagged Management | 99         | red                   |

## Switch Routing Layout

```
............................. Windows ............................
┌────────────────────────────────────────┬───────────────────────┐
│  Living Room                           │  Bedroom              │
│                           ┌──────────┐ │  ┌──────────┐         │
│                           │   swlv   │ │  │   swbd   │         │
│                           │ TK US UG │ │  │ TK US UG │         │
│  Work Area                └──────────┘ │  └──────────┘         │
│   ┌──────────────┐             ▲       :       ▲               │
│   │     swwk     │             ║       :       ║               │
│   │ TKM US UG UM │             ║       :       ║               │
│   └──────────────┘             ║       :       ║               │
│...............  ▲              ║       │       ║               │
│  Kitchen     :  ║              ║       │       ║               │
│              :  ║  Ceiling     TK      :       TK              │
│              :  ║  ┌──────┐    ║       :       ║               │
│              : TKM │ gwap │    ║       :       ║               │
│              :  ║  └──────┘    ║       │       ║               │
│              :  ║     ▲        ║       │       ║               │
│              :  ║     TK       ║       │       ║               │
├──────────────┐  ║     ║        ║       └───────╪───────────────┤
│ Utility Room │  ║     ║        ║               ║  Front Room   │
│  ┌────────┐  │  ║     ║        ║               ║               │
│  │  swut  ╞══╪══╝     ║        ║               ║               │
│  │        ╞══╪════════╝        ║               ║               │
│  │ TK TKM ╞══╪═════════════════╝               ║               │
│  │        ╞══╪═════════════════════════════════╝               │
│  │        ╞══╪══════ TKM ══════╗     Server Rack               │
│  └────────┘  │                 ║ ┌─────────────────┐    Cable  │
│              │                 ╚►│      swsv       │~~~ Outlet │
│              │                   │ TK TKM US UG UM │    (ISP)  │
│              │   ┌──────────┐    └────────╤────────┘           │
│              │   │   swfr   │◄════ TK ════╝                    │
│              │   │ TK US UG │                                  │
│              │   └──────────┘                                  │
└──────────────┴─────────────────────────────────────────────────┘

Legend: ─ │ ┌ ┐ └ ┘  Room walls     . :  Open / Doors / Windows

        ═ ║ ╔ ╗ ╚ ╝  Cat6 home-run  ~~~  ISP coax feed
```

