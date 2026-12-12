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

  lanNets = config.custom.infrastructure.lanNetworks;
  trustedSubnet = "trusted";
  guestSubnet = "guest";

in {

  imports = [ ./router-base.nix ];

  config = {
    custom.infrastructure.zoneName = "lsa";

    custom.infrastructure.lanNetworks.subnets = {
      "${trustedSubnet}" = {
        vlanId = 10;
        subnetPrefix = "192.168.10";
        gatewayOctet = 1;
        selfAssignedRange = { start = 10; end = 49; };
        dhcpStaticRange = { start = 50; end = 99; };
        dhcpDynamicRange = { start = 100; end = 159; };
      };
      "${guestSubnet}" = {
        vlanId = 20;
        subnetPrefix = "192.168.20";
        gatewayOctet = 1;
        selfAssignedRange = { start = 10; end = 49; };
        dhcpStaticRange = { start = 50; end = 99; };
        dhcpDynamicRange = { start = 100; end = 159; };
      };
    };

    custom.infrastructure.lanNetworks.staticIpAssignments = {
      # Wireless access point.
      gwap = {
        subnet = trustedSubnet;
        assignmentType = "self-assigned";
        lastIpOctetAssignment = 10;
        blockWanAccess = true;
      };
      # Front room switch.
      swfr = {
        subnet = trustedSubnet;
        assignmentType = "self-assigned";
        lastIpOctetAssignment = 11;
        blockWanAccess = true;
      };
      # Living room switch.
      swlv = {
        subnet = trustedSubnet;
        assignmentType = "self-assigned";
        lastIpOctetAssignment = 12;
        blockWanAccess = true;
      };
      # Bedroom switch.
      swbd = {
        subnet = trustedSubnet;
        assignmentType = "self-assigned";
        lastIpOctetAssignment = 13;
        blockWanAccess = true;
      };
      # Front room printer-scanner.
      frontRoomPrinter = {
        subnet = trustedSubnet;
        assignmentType = "dhcp";
        lastIpOctetAssignment = 51;
        mac = "94:DD:F8:48:09:B0";
        blockWanAccess = true;
      };
    };

    custom.system.nftables.trustedInterfaces = [
      lanNets.subnets.${trustedSubnet}.computedInterfaceName
    ];
    custom.system.nftables.guestInterfaces = [
      lanNets.subnets.${guestSubnet}.computedInterfaceName
    ];
  };

}

