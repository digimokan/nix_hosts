# PiKVM V4 Plus Configuration

This guide has instructions for initial setup, configuration and update
of a PiKVM V4 Plus and two linked PiKVM Switches.

## Table Of Contents

* [Initial Setup](#initial-setup)
    * [Initial Hardware Purchases](#initial-hardware-purchases)
    * [Initial Installation](#initial-installation)
    * [Initial Hardware Connections](#initial-hardware-connections)
        * [Hardware Arrangement](#hardware-arrangement)
        * [PiKVM V4 Plus](#pikvm-v4-plus)
        * [PiKVM Switch 1](#pikvm-switch-1)
        * [PiKVM Switch 2](#pikvm-switch-2)
    * [Initial Software Configuration](#initial-software-configuration)
        * [Initial Power Up And Login](#initial-power-up-and-login)
        * [Initial Administration](#initial-administration)
* [Updating The OS](#updating-the-os)

## Initial Setup

### Initial Hardware Purchases

* 1x [PiKVM V4 Plus](https://www.amazon.com/dp/B0CVB82PXY)

* 1x [SanDisk Micro SD Card](https://www.amazon.com/SanDisk-Endurance-SDSQQVR-256G-GN6IA-Everything-Stromboli/dp/B08HVXZNTN/)

* 2x [PiKVM Switch](https://www.amazon.com/PiKVM-Switch-Multiport-Extender-Plus/dp/B0DY2YC1KR/)

### Initial Installation

See [Upstream Handbook](https://docs.pikvm.org/flashing_os/).

1. Download KVM V4 Plus zipped archive from the Handbook page.

2. Extract the V4 Plus image:

   ```shell
   $ xz --decompress v4plus-hdmi-rpi4-aarch64-latest.img.xz
   ```

3. Flash the image to a Micro SD card:

   ```shell
   $ dd if=v4plus-hdmi-rpi4-aarch64-latest.img of=/dev/da[n]
   ```

4. Insert the Micro SD card into the PiKVM V4 Plus Micro SD card slot. __Note
   the existing card is seated flush with the bottom of the slot. You will need
   to pull it out with a tweezers.__

### Initial Hardware Connections

#### Hardware Arrangement

```
┌────────────────────┐   ┌────────────────────┐   ┌─────────────┐
│   PiKVM Switch 2   │---│   PiKVM Switch 1   │---│PiKVM V4 Plus│
└────────FRONT───────┘   └────────FRONT───────┘   └────FRONT────┘
```

#### PiKVM V4 Plus

##### Front

See [Handbook](https://docs.pikvm.org/v4/#__tabbed_1_1).

```
┌──────────────────────────────────────┐
│                                      │
│  ┌DC┐LINK       ┌──USB-A──┐  ┌RJ45┐  │
│  │  │PWR        │         │  │    │  │
│  └──┘OUT        └─────────┘  └────┘  │
│                 AUX USB 1    SERIAL  │
│                                      │
│                                      │
│                             ┌RJ45┐   │
│  ┌USB-C─┐ ┌──────┐ ┌USB-C─┐ │    │   │
│  └──5V──┘ └──────┘ └──────┘ └────┘   │
│    N/A    MICRO SD  SERIAL   ETH     │
│                                      │
└──────────────────────────────────────┘
```

* Top Row
    * `LINK PWR OUT`: to PiKVM Switch 1 `LINK PWR IN`
    * `AUX USB-1`: N/A
    * `SERIAL`: N/A
* Second Row
    * `USB-C 5V`: N/A
    * `MICRO SD`: contains flashed PiKVM OS
    * `SERIAL`: N/A
    * `ETH`: to LAN

##### Back

See [Handbook](https://docs.pikvm.org/v4/#__tabbed_1_2).

```
┌──────────────────────────────────────┐
│                                      │
│  ┌──USB-A──┐    ┌────┐    ┌────┐     │
│  │         │   ┌┘HDMI└┐  ┌┘HDMI└┐    │
│  └─────────┘   └──────┘  └──────┘    │
│  LINK CTL OUT    N/A       N/A       │
│                                      │
│                                      │
│  ┌RJ45┐               ┌──────┐       │
│  │ATX │ ┌USB-C─┐      └┐HDMI┌┘       │
│  └────┘ └──────┘       └────┘        │
│   N/A  LINK USB OUT  LINK VID OUT    │
│                                      │
└──────────────────────────────────────┘
```

* Top Row
    * `LINK CTL OUT`: to PiKVM Switch 1 `LINK CTL IN`
    * `HDMI`: N/A
    * `HDMI`: N/A
* Second Row
    * `RJ45 ATX`: N/A
    * `LINK USB OUT`: to PiKVM Switch 1 `LINK USB IN`
    * `LINK VID OUT`: to PiKVM Switch 1 `LINK VID IN`

#### PiKVM Switch 1

See [Handbook](https://docs.pikvm.org/switch/#setup).

##### Front

```
┌───────────────────────────────────────────────────────────────────────────┐
│     DEVICE 4     ┊     DEVICE 3     ┊     DEVICE 2     ┊     DEVICE 1     │
│                  ┊                  ┊                  ┊                  │
│ ┌──────┐         ┊ ┌──────┐         ┊ ┌──────┐         ┊ ┌──────┐         │
│ └┐HDMI┌┘         ┊ └┐HDMI┌┘         ┊ └┐HDMI┌┘         ┊ └┐HDMI┌┘         │
│  └────┘          ┊  └────┘          ┊  └────┘          ┊  └────┘          │
│                  ┊                  ┊                  ┊                  │
│                  ┊                  ┊                  ┊                  │
│ ┌RJ45┐           ┊ ┌RJ45┐           ┊ ┌RJ45┐           ┊ ┌RJ45┐           │
│ │ATX │   ┌USB-C─┐┊ │ATX │   ┌USB-C─┐┊ │ATX │   ┌USB-C─┐┊ │ATX │   ┌USB-C─┐│
│ └────┘   └──────┘┊ └────┘   └──────┘┊ └────┘   └──────┘┊ └────┘   └──────┘│
│                  ┊                  ┊                  ┊                  │
│                  ┊                  ┊                  ┊                  │
└───────────────────────────────────────────────────────────────────────────┘
```

* `HDMI`: to a device's HDMI output
* `USB-C`: to a device's USB-A or USB-C port
* `RJ45 ATX`: to a device's ATX power control (possibly N/A)

##### Back

```
┌───────────────────────────────────────────────────────────────────────────┐
│                                                                           │
│                                                                           │
│         ┌──────┐          ┌DC┐                ┌──────┐          ┌DC┐      │
│         └┐HDMI┌┘          │PWR                └┐HDMI┌┘          │PWR      │
│          └────┘           └──┘                 └────┘           └──┘      │
│        LINK VID IN     LINK PWR IN          LINK VID OUT    LINK PWR OUT  │
│                                                                           │
│                                                                           │
│ ┌USB-C─┐        ┌USB-C─┐              ┌USB-C─┐        ┌USB-C─┐            │
│ └──────┘        └──────┘              └──────┘        └──────┘            │
│LINK CTL IN    LINK USB IN           LINK CTL OUT    LINK USB OUT          │
│                                                                           │
└───────────────────────────────────────────────────────────────────────────┘
```

* Inputs From PiKVM V4 Plus
    * `LINK VID IN`: from PiKVM V4 Plus `LINK VID OUT`
    * `LINK PWR IN`: from PiKVM V4 Plus `LINK PWR OUT`
    * `LINK CTL IN`: from PiKVM V4 Plus `LINK CTL OUT`
    * `LINK USB IN`: from PiKVM V4 Plus `LINK USB OUT`
* Outputs To PiKVM Switch 2
    * `LINK VID OUT`: to PiKVM Switch 2 `LINK VID IN`
    * `LINK PWR OUT`: to PiKVM Switch 2 `LINK PWR IN`
    * `LINK CTL OUT`: to PiKVM Switch 2 `LINK CTL IN`
    * `LINK USB OUT`: to PiKVM Switch 2 `LINK USB IN`

#### PiKVM Switch 2

See [Handbook](https://docs.pikvm.org/switch/#setup).

##### Front

```
┌───────────────────────────────────────────────────────────────────────────┐
│     DEVICE 4     ┊     DEVICE 3     ┊     DEVICE 2     ┊     DEVICE 1     │
│                  ┊                  ┊                  ┊                  │
│ ┌──────┐         ┊ ┌──────┐         ┊ ┌──────┐         ┊ ┌──────┐         │
│ └┐HDMI┌┘         ┊ └┐HDMI┌┘         ┊ └┐HDMI┌┘         ┊ └┐HDMI┌┘         │
│  └────┘          ┊  └────┘          ┊  └────┘          ┊  └────┘          │
│                  ┊                  ┊                  ┊                  │
│                  ┊                  ┊                  ┊                  │
│ ┌RJ45┐           ┊ ┌RJ45┐           ┊ ┌RJ45┐           ┊ ┌RJ45┐           │
│ │ATX │   ┌USB-C─┐┊ │ATX │   ┌USB-C─┐┊ │ATX │   ┌USB-C─┐┊ │ATX │   ┌USB-C─┐│
│ └────┘   └──────┘┊ └────┘   └──────┘┊ └────┘   └──────┘┊ └────┘   └──────┘│
│                  ┊                  ┊                  ┊                  │
│                  ┊                  ┊                  ┊                  │
└───────────────────────────────────────────────────────────────────────────┘
```

* `HDMI`: to a device's HDMI output
* `USB-C`: to a device's USB-A or USB-C port
* `RJ45 ATX`: to a device's ATX power control (possibly N/A)

##### Back

```
┌───────────────────────────────────────────────────────────────────────────┐
│                                    ┊                                      │
│                                    ┊                                      │
│         ┌──────┐          ┌DC┐     ┊           ┌──────┐          ┌DC┐     │
│         └┐HDMI┌┘          │PWR     ┊           └┐HDMI┌┘          │PWR     │
│          └────┘           └──┘     ┊            └────┘           └──┘     │
│        LINK VID IN     LINK PWR IN ┊         LINK VID OUT    LINK PWR OUT │
│                                    ┊                                      │
│                                    ┊                                      │
│ ┌USB-C─┐        ┌USB-C─┐           ┊   ┌USB-C─┐        ┌USB-C─┐           │
│ └──────┘        └──────┘           ┊   └──────┘        └──────┘           │
│LINK CTL IN    LINK USB IN          ┊ LINK CTL OUT    LINK USB OUT         │
│                                    ┊                                      │
└───────────────────────────────────────────────────────────────────────────┘
```

* Inputs From PiKVM Switch 1
    * `LINK VID IN`: from PiKVM Switch 1 `LINK VID OUT`
    * `LINK PWR IN`: from PiKVM Switch 1 `LINK PWR OUT`
    * `LINK CTL IN`: from PiKVM Switch 1 `LINK CTL OUT`
    * `LINK USB IN`: from PiKVM Switch 1 `LINK USB OUT`
* Output To Power Supply
    * `LINK VID OUT`: N/A
    * `LINK PWR OUT`: to 12V power supply
    * `LINK CTL OUT`: N/A
    * `LINK USB OUT`: N/A

### Initial Software Configuration

#### Initial Power Up And Login

See [Handbook](https://docs.pikvm.org/v4/#access-pikvm).

1. Connect AC power supply to PiKVM Switch 2 `LINK PWR OUT`. PiKVM and
   Switches should power up automatically.

2. PiKVM V4 Plus should start up and display its IP address on its LCD panel.

3. Connect to the PiKVM IP address.

4. For the initial login, log in as user `root`, with password `root`.

#### Initial Administration

See [Handbook](https://docs.pikvm.org/v4/#change-the-default-passwords).

1. On the dashboard, click the `Terminal` button.

2. Switch to the root user:

   ```
   su -
   ```

3. Change SD card to _write mode_:

   ```
   rw
   ```

4. Change root password:

   ```
   passwd root
   ```

5. Change admin (web login user) password:

   ```
   kvmd-htpasswd set admin
   ```

6. Change SD card to _read-only mode_:

   ```
   ro
   ```

7. Exit the terminal:

   ```
   exit
   ```

## Updating The OS

See [Handbook](https://docs.pikvm.org/v4/#Updating%20PiKVM%20OS).

Note: the following commands update the PiKVM V4 Plus unit, along with
all attached PiKVM Switches.

1. On the dashboard, click the `Terminal` button.

2. Switch to the root user:

   ```
   su -
   ```

3. Update the main unit:

   ```
   pikvm-update
   ```

4. Wait for the unit to reboot.

