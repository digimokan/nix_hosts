/**
  params:
    config: final, merged config tree of entire system, shared among modules
    lib: Nixpkgs library utility functions (like lib.mkIf)
    pkgs: fully configured Nixpkgs package set, based on "system"
    options: merged tree of all option _declarations_ across the system
  output (attribute set):
    imports: A list of other files or modules to include
    options: merged tree of all option _declarations_ across the system
    config: final, merged config tree of entire system, shared among modules
  allArgs: all other args passed into this function (normally ignored with ...)
*/
{ config, lib, pkgs, options, ... }@allArgs:

let

  cfg = config.custom.infrastructure.lanNetworks;

  octetRangeModule = lib.types.submodule {
    options = {
      start = lib.mkOption {
        type = lib.types.ints.between 1 254;
        description = "Inclusive starting final IPv4 octet for this range.";
      };

      end = lib.mkOption {
        type = lib.types.ints.between 1 254;
        description = "Inclusive ending final IPv4 octet for this range.";
      };
    };
  };

  subnetModule = lib.types.submodule ({ config, ... }: {
    options = {
      subnetId = lib.mkOption {
        type = lib.types.nullOr lib.types.ints.positive;
        default = config.vlanId;
        description = ''
          Stable positive integer ID for this subnet (used to key DHCP lease
          databases). Auto-defaults to vlanId when set; must be set explicitly
          for flat subnets (e.g., 1).
        '';
      };

      vlanId = lib.mkOption {
        type = lib.types.nullOr (lib.types.ints.between 1 4094);
        default = null;
        description = ''
          802.1Q VLAN tag (1-4094). Leave null for a flat, untagged physical
          interface.
        '';
      };

      physicalInterface = lib.mkOption {
        type = lib.types.str;
        description = ''
          Physical NIC name (e.g., "enp2s0"). Acts as the VLAN parent if
          vlanId is set, or the direct LAN interface if vlanId is null.
        '';
      };

      subnetPrefix = lib.mkOption {
        type = lib.types.str;
        description = ''
          First three octets of the /24 IPv4 subnet (e.g., "192.168.10").
        '';
      };

      gatewayOctet = lib.mkOption {
        type = lib.types.ints.between 1 254;
        description = ''
          Final IPv4 octet assigned to the router gateway in this /24
          (e.g., 1). Must be declared explicitly per subnet.
        '';
      };

      selfAssignedRange = lib.mkOption {
        type = octetRangeModule;
        description = ''
          Inclusive final-octet range reserved for devices that configure
          their own static IP (assignmentType = "self-assigned"). Must be
          declared explicitly per subnet.
        '';
      };

      dhcpStaticRange = lib.mkOption {
        type = octetRangeModule;
        description = ''
          Inclusive final-octet range reserved for DHCP static MAC
          reservations (assignmentType = "dhcp"). Must be declared explicitly
          per subnet.
        '';
      };

      dhcpDynamicRange = lib.mkOption {
        type = octetRangeModule;
        description = ''
          Inclusive final-octet range served as the dynamic DHCP pool
          for unreserved clients. Must be declared explicitly per subnet.
        '';
      };

      dnsIpAddrsToServe = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ config.computedGatewayIpAddr ];
        description = ''
          DNS server IPs pushed to DHCP clients. Defaults to this subnet's
          gateway IP (e.g., [ "192.168.10.1" ]).
        '';
      };

      computedInterfaceName = lib.mkOption {
        type = lib.types.str;
        readOnly = true;
        description = ''
          Computed Linux interface name for this subnet.
          e.g., "vlan10" (VLAN) or "enp2s0" (flat)
        '';
      };

      computedGatewayIpAddr = lib.mkOption {
        type = lib.types.str;
        readOnly = true;
        description = ''
          Computed IPv4 gateway address for this subnet.
          e.g., "192.168.10.1"
        '';
      };

      computedSubnetCidr = lib.mkOption {
        type = lib.types.str;
        readOnly = true;
        description = ''
          Computed /24 CIDR block for this subnet.
          e.g., "192.168.10.0/24"
        '';
      };

      computedDhcpPoolRange = lib.mkOption {
        type = lib.types.str;
        readOnly = true;
        description = ''
          Computed dynamic DHCP pool range string for this subnet.
          e.g., "192.168.10.100 - 192.168.10.200"
        '';
      };
    };

    config = {
      computedInterfaceName =
        if config.vlanId != null then
          "vlan${toString config.vlanId}"
        else
          config.physicalInterface;
      computedGatewayIpAddr =
        "${config.subnetPrefix}.${toString config.gatewayOctet}";
      computedSubnetCidr = "${config.subnetPrefix}.0/24";
      computedDhcpPoolRange = (
        "${config.subnetPrefix}.${toString config.dhcpDynamicRange.start}"
        + " - "
        + "${config.subnetPrefix}.${toString config.dhcpDynamicRange.end}"
      );
    };
  });

  staticAssignmentModule = lib.types.submodule {
    options = {
      subnet = lib.mkOption {
        type = lib.types.str;
        description = ''
          Key name of a subnet declared in
          custom.infrastructure.lanNetworks.subnets.
          e.g., "trusted", "guest", or "lan"
        '';
      };

      assignmentType = lib.mkOption {
        type = lib.types.enum [ "dhcp" "self-assigned" ];
        description = ''
          How this device receives its static IP:
          - "dhcp": served via MAC reservation (requires mac, must fall
            in the subnet's dhcpStaticRange).
          - "self-assigned": configured directly on the device (mac must be
            null, must fall in the subnet's selfAssignedRange).
        '';
      };

      lastIpOctetAssignment = lib.mkOption {
        type = lib.types.ints.between 1 254;
        description = ''
          Final IPv4 octet assigned to this device in its subnet.
          e.g., 50 (resolves to "192.168.10.50" on a "192.168.10" subnet)
        '';
      };

      mac = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = ''
          Hardware MAC address.
          Required when assignmentType is "dhcp"; must be null when "self-assigned".
          e.g., "AA:BB:CC:DD:EE:01" (prefer upper case)
        '';
      };

      blockWanAccess = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          If true, include this device's computed IP in computedWanBlockedIps.
        '';
      };
    };
  };

in {

  options.custom.infrastructure.lanNetworks = {
    subnets = lib.mkOption {
      type = lib.types.attrsOf subnetModule;
      default = {};
      description = "Manifest of /24 LAN/VLAN subnets managed by this router.";
    };

    staticIpAssignments = lib.mkOption {
      type = lib.types.attrsOf staticAssignmentModule;
      default = {};
      description = ''
        Manifest of static IPv4 assignments (both DHCP reservations and
        self-assigned static hosts) and their WAN egress rules.
      '';
    };

    computedVlanConfigs = lib.mkOption {
      type = lib.types.attrs;
      readOnly = true;
      description = ''
        Computed attrset of 802.1Q VLAN definitions keyed by interface name.
        e.g., { vlan10 = { id = 10; interface = "enp2s0"; }; }
      '';
    };

    computedInterfaceIpv4Addrs = lib.mkOption {
      type = lib.types.attrs;
      readOnly = true;
      description = ''
        Computed attrset of static gateway IPv4 addresses keyed by interface.
        e.g., { vlan10 = { address = "192.168.10.1"; prefixLength = 24; }; }
      '';
    };

    computedAllInterfaceNames = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      readOnly = true;
      description = ''
        Computed list of all LAN/VLAN interface names across declared subnets.
        e.g., [ "vlan10" "vlan20" ] or [ "enp2s0" ]
      '';
    };

    computedGatewayIpAddrs = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      readOnly = true;
      description = ''
        Computed list of gateway IPv4 addresses across all declared subnets.
        e.g., [ "192.168.10.1" "192.168.20.1" ] or [ "192.168.1.1" ]
      '';
    };

    computedSubnetCidrs = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      readOnly = true;
      description = ''
        Computed list of /24 CIDR blocks across all declared subnets.
        e.g., [ "192.168.10.0/24" "192.168.20.0/24" ] or [ "192.168.1.0/24" ]
      '';
    };

    computedDhcpSubnets = lib.mkOption {
      type = lib.types.listOf lib.types.attrs;
      readOnly = true;
      description = ''
        Computed list of DHCPv4 subnet definitions for each declared subnet.
        Includes only staticIpAssignments where assignmentType = "dhcp".
        e.g., [ {
          id = 10;
          subnet = "192.168.10.0/24";
          pool = "192.168.10.100 - 192.168.10.200";
          gateway = "192.168.10.1";
          dnsIpAddrsToServe = [ "192.168.10.1" ];
          staticIpAddrReservations = {
            "AA:BB:CC:DD:EE:01" = "192.168.10.50";
          };
        } ]
      '';
    };

    computedWanBlockedIps = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      readOnly = true;
      description = ''
        Computed list of static IPs (both "dhcp" and "self-assigned") where
        blockWanAccess = true.
        e.g., [ "192.168.10.50" "192.168.20.50" ]
      '';
    };
  };

  config = let
    subnetList = builtins.attrValues cfg.subnets;
    vlanSubnets = builtins.filter (sub: sub.vlanId != null) subnetList;
    allIfaces = builtins.map (sub: sub.computedInterfaceName) subnetList;
    allSubnetIds = builtins.map (sub: sub.subnetId) (
      builtins.filter (sub: sub.subnetId != null) subnetList
    );
    allSubnetCidrs = builtins.map (sub: sub.computedSubnetCidr) subnetList;

    resolveAssignmentIp = assignCfg:
      let
        targetSubnet = cfg.subnets.${assignCfg.subnet} or null;
        prefix =
          if targetSubnet != null then
            targetSubnet.subnetPrefix
          else
            "0.0.0";
      in "${prefix}.${toString assignCfg.lastIpOctetAssignment}";

    assignmentEntries = lib.mapAttrsToList (deviceName: assignCfg: {
      inherit deviceName;
      inherit (assignCfg)
        subnet assignmentType lastIpOctetAssignment mac blockWanAccess;
      ipAddr = resolveAssignmentIp assignCfg;
    }) cfg.staticIpAssignments;

    allAssignedMacs = builtins.map
      (entry: lib.strings.toLower entry.mac)
      (builtins.filter (entry: entry.mac != null) assignmentEntries);
    allAssignedIps = builtins.map (entry: entry.ipAddr) assignmentEntries;

    inRange = octet: range: octet >= range.start && octet <= range.end;

    mkSubnetAssertions = subnetName: sub:
      let
        octetRegex = "(25[0-5]|2[0-4][0-9]|1[0-9]{2}|[1-9]?[0-9])";
        prefixRegex = "^${octetRegex}\\.${octetRegex}\\.${octetRegex}$";
        isValidRange = range: range.start <= range.end;
        rangesOverlap = rangeA: rangeB:
          rangeA.start <= rangeB.end && rangeB.start <= rangeA.end;
        namedRanges = [
          { name = "selfAssignedRange"; range = sub.selfAssignedRange; }
          { name = "dhcpStaticRange"; range = sub.dhcpStaticRange; }
          { name = "dhcpDynamicRange"; range = sub.dhcpDynamicRange; }
        ];
        rangePairs = [
          {
            nameA = "selfAssignedRange";
            rangeA = sub.selfAssignedRange;
            nameB = "dhcpStaticRange";
            rangeB = sub.dhcpStaticRange;
          }
          {
            nameA = "selfAssignedRange";
            rangeA = sub.selfAssignedRange;
            nameB = "dhcpDynamicRange";
            rangeB = sub.dhcpDynamicRange;
          }
          {
            nameA = "dhcpStaticRange";
            rangeA = sub.dhcpStaticRange;
            nameB = "dhcpDynamicRange";
            rangeB = sub.dhcpDynamicRange;
          }
        ];
      in [
        {
          assertion = sub.subnetId != null;
          message = (
            "Subnet '${subnetName}' in lanNetworks requires an explicit "
            + "subnetId (auto-derivation only applies when vlanId is set)."
          );
        }
        {
          assertion = builtins.match prefixRegex sub.subnetPrefix != null;
          message = (
            "Subnet '${subnetName}' has invalid subnetPrefix "
            + "'${sub.subnetPrefix}'. "
            + "Expected 'A.B.C' with each octet in 0-255."
          );
        }
      ]
      ++ builtins.map (r: {
        assertion = isValidRange r.range;
        message = (
          "Subnet '${subnetName}' ${r.name} start (${toString r.range.start}) "
          + "must be <= end (${toString r.range.end})."
        );
      }) namedRanges
      ++ builtins.map (r: {
        assertion = !(inRange sub.gatewayOctet r.range);
        message = (
          "Subnet '${subnetName}' gatewayOctet (${toString sub.gatewayOctet}) "
          + "falls inside ${r.name} "
          + "(${toString r.range.start}-${toString r.range.end})."
        );
      }) namedRanges
      ++ builtins.map (pair: {
        assertion = !(rangesOverlap pair.rangeA pair.rangeB);
        message = (
          "Subnet '${subnetName}' ${pair.nameA} "
          + "(${toString pair.rangeA.start}-${toString pair.rangeA.end}) "
          + "overlaps with ${pair.nameB} "
          + "(${toString pair.rangeB.start}-${toString pair.rangeB.end})."
        );
      }) rangePairs;

    mkAssignmentAssertions = deviceName: assignCfg:
      let
        sub = cfg.subnets.${assignCfg.subnet} or null;
        macRegex = "^([0-9a-fA-F]{2}:){5}[0-9a-fA-F]{2}$";
      in [
        {
          assertion = builtins.hasAttr assignCfg.subnet cfg.subnets;
          message = (
            "Static IP assignment '${deviceName}' references unknown subnet "
            + "'${assignCfg.subnet}'."
          );
        }
        {
          assertion =
            (assignCfg.assignmentType == "dhcp") -> (assignCfg.mac != null);
          message = (
            "Static IP assignment '${deviceName}' has assignmentType "
            + "\"dhcp\" and requires a non-null mac address."
          );
        }
        {
          assertion =
            (assignCfg.assignmentType == "dhcp" && assignCfg.mac != null)
            -> (builtins.match macRegex assignCfg.mac != null);
          message = (
            "Static IP assignment '${deviceName}' MAC "
            + "'${toString assignCfg.mac}' is invalid. "
            + "Must be XX:XX:XX:XX:XX:XX."
          );
        }
        {
          assertion =
            (assignCfg.assignmentType == "self-assigned")
            -> (assignCfg.mac == null);
          message = (
            "Static IP assignment '${deviceName}' has assignmentType "
            + "\"self-assigned\" and must not specify a mac address."
          );
        }
        {
          assertion =
            (assignCfg.assignmentType == "dhcp" && sub != null)
            -> (inRange assignCfg.lastIpOctetAssignment sub.dhcpStaticRange);
          message = (
            "Static IP assignment '${deviceName}' (dhcp) "
            + "lastIpOctetAssignment "
            + "(${toString assignCfg.lastIpOctetAssignment}) must fall "
            + "within dhcpStaticRange "
            + "(${toString sub.dhcpStaticRange.start}-"
            + "${toString sub.dhcpStaticRange.end}) of subnet "
            + "'${assignCfg.subnet}'."
          );
        }
        {
          assertion =
            (assignCfg.assignmentType == "self-assigned" && sub != null)
            -> (inRange assignCfg.lastIpOctetAssignment sub.selfAssignedRange);
          message = (
            "Static IP assignment '${deviceName}' (self-assigned) "
            + "lastIpOctetAssignment "
            + "(${toString assignCfg.lastIpOctetAssignment}) must fall "
            + "within selfAssignedRange "
            + "(${toString sub.selfAssignedRange.start}-"
            + "${toString sub.selfAssignedRange.end}) of subnet "
            + "'${assignCfg.subnet}'."
          );
        }
      ];
  in {
    custom.infrastructure.lanNetworks = {
      computedVlanConfigs = builtins.listToAttrs (
        builtins.map (sub: lib.nameValuePair sub.computedInterfaceName {
          id = sub.vlanId;
          interface = sub.physicalInterface;
        }) vlanSubnets
      );

      computedInterfaceIpv4Addrs = builtins.listToAttrs (
        builtins.map (sub: lib.nameValuePair sub.computedInterfaceName {
          address = sub.computedGatewayIpAddr;
          prefixLength = 24;
        }) subnetList
      );

      computedAllInterfaceNames = allIfaces;

      computedGatewayIpAddrs =
        builtins.map (sub: sub.computedGatewayIpAddr) subnetList;

      computedSubnetCidrs =
        builtins.map (sub: sub.computedSubnetCidr) subnetList;

      computedDhcpSubnets = lib.mapAttrsToList (subnetName: sub: {
        id = if sub.subnetId != null then sub.subnetId else 1;
        subnet = sub.computedSubnetCidr;
        pool = sub.computedDhcpPoolRange;
        gateway = sub.computedGatewayIpAddr;
        dnsIpAddrsToServe = sub.dnsIpAddrsToServe;
        staticIpAddrReservations = builtins.listToAttrs (
          builtins.map (entry: lib.nameValuePair entry.mac entry.ipAddr) (
            builtins.filter (entry:
              entry.subnet == subnetName
              && entry.assignmentType == "dhcp"
              && entry.mac != null
            ) assignmentEntries
          )
        );
      }) cfg.subnets;

      computedWanBlockedIps = builtins.map (entry: entry.ipAddr) (
        builtins.filter (entry: entry.blockWanAccess) assignmentEntries
      );
    };

    assertions = [
      {
        assertion = builtins.length (lib.unique allIfaces) ==
          builtins.length allIfaces;
        message = (
          "Duplicate computed interface names in "
          + "custom.infrastructure.lanNetworks.subnets. "
          + "Check for duplicate vlanId or physicalInterface entries."
        );
      }
      {
        assertion = builtins.length (lib.unique allSubnetIds) ==
          builtins.length allSubnetIds;
        message = (
          "Duplicate subnetId found in "
          + "custom.infrastructure.lanNetworks.subnets."
        );
      }
      {
        assertion = builtins.length (lib.unique allSubnetCidrs) ==
          builtins.length allSubnetCidrs;
        message = (
          "Duplicate computedSubnetCidr found in "
          + "custom.infrastructure.lanNetworks.subnets. "
          + "Check for duplicate subnetPrefix or vlanId entries."
        );
      }
      {
        assertion = builtins.length (lib.unique allAssignedMacs) ==
          builtins.length allAssignedMacs;
        message = (
          "Duplicate MAC address found in "
          + "custom.infrastructure.lanNetworks.staticIpAssignments."
        );
      }
      {
        assertion = builtins.length (lib.unique allAssignedIps) ==
          builtins.length allAssignedIps;
        message = (
          "Duplicate static IPv4 address found in "
          + "custom.infrastructure.lanNetworks.staticIpAssignments."
        );
      }
    ]
    ++ lib.concatLists (lib.mapAttrsToList mkSubnetAssertions cfg.subnets)
    ++ lib.concatLists (
      lib.mapAttrsToList mkAssignmentAssertions cfg.staticIpAssignments
    );
  };

}

