# bluetooth from PureSwift/Bluetooth at 8.2.2, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub, swift-syntax }:

mkSwiftPackage {
  pname = "bluetooth";
  version = "8.2.2";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "Bluetooth";
    rev = "cefc2ba49e8b8ce56d85148c66334428afe4876d";
    hash = "sha256-ea+BxQSLTUHZ2KiF+QkskClx5+p7xwWdTdjftGwhme8=";
  };
  swiftDependencies = [ swift-syntax ];
  cLibraries = [  ];
  spec = {
    package = "bluetooth";
    modules = [
      {
        name = "Bluetooth";
        kind = "swift";
        platforms = [ "target" ];
        macros = [ "BluetoothMacros" ];
        swiftVersion = "6";
        swiftDefines = [ "SWIFTPM_ENABLE_MACROS" ];
      }
      {
        name = "BluetoothMetadata";
        kind = "swift";
        platforms = [ "host" "target" ];
        resources = [
          {
            path = "Resources/CompanyIdentifier.json";
            rule = "copy";
          }
          {
            path = "Resources/CharacteristicUUID.json";
            rule = "copy";
          }
          {
            path = "Resources/DeclarationUUID.json";
            rule = "copy";
          }
          {
            path = "Resources/DescriptorUUID.json";
            rule = "copy";
          }
          {
            path = "Resources/ServiceUUID.json";
            rule = "copy";
          }
          {
            path = "Resources/MemberUUID.json";
            rule = "copy";
          }
          {
            path = "Resources/UnitIdentifier.json";
            rule = "copy";
          }
        ];
        swiftVersion = "6";
        swiftDefines = [ "SWIFTPM_ENABLE_PLUGINS" ];
      }
      {
        name = "BluetoothGAP";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "Bluetooth" ];
        swiftVersion = "6";
        swiftDefines = [ "SWIFTPM_ENABLE_PLUGINS" ];
      }
      {
        name = "BluetoothGATT";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "Bluetooth" ];
        swiftVersion = "6";
        swiftDefines = [ "SWIFTPM_ENABLE_PLUGINS" ];
      }
      {
        name = "BluetoothHCI";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "Bluetooth" "BluetoothGAP" ];
        swiftVersion = "6";
        swiftDefines = [ "SWIFTPM_ENABLE_PLUGINS" ];
      }
      {
        name = "BluetoothSDP";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "Bluetooth" ];
        swiftVersion = "6";
        swiftDefines = [ "SWIFTPM_ENABLE_PLUGINS" ];
      }
    ];
    tools = [
      {
        name = "GenerateBluetooth";
        kind = "tool";
        deps = [ "BluetoothMetadata" ];
        swiftVersion = "6";
      }
      {
        name = "BluetoothMacros";
        kind = "macro";
        deps = [ "SwiftSyntaxMacros" "SwiftCompilerPlugin" ];
        swiftVersion = "6";
      }
    ];
    generate = [
      {
        module = "Bluetooth";
        tool = "GenerateBluetooth";
        arguments = [ "companyIdentifier" "$OUT/CompanyIdentifiers.swift" ];
      }
      {
        module = "Bluetooth";
        tool = "GenerateBluetooth";
        arguments = [ "companyIdentifierMetadata" "$OUT/CompanyIdentifierNames.swift" ];
      }
      {
        module = "Bluetooth";
        tool = "GenerateBluetooth";
        arguments = [ "unitIdentifier" "$OUT/UnitIdentifiers.swift" ];
      }
      {
        module = "Bluetooth";
        tool = "GenerateBluetooth";
        arguments = [ "uuid" "Service" "$OUT/ServiceUUID.swift" ];
      }
      {
        module = "Bluetooth";
        tool = "GenerateBluetooth";
        arguments = [ "uuid" "Characteristic" "$OUT/CharacteristicUUID.swift" ];
      }
      {
        module = "Bluetooth";
        tool = "GenerateBluetooth";
        arguments = [ "uuid" "Descriptor" "$OUT/DescriptorUUID.swift" ];
      }
      {
        module = "Bluetooth";
        tool = "GenerateBluetooth";
        arguments = [ "uuid" "Member" "$OUT/MemberUUID.swift" ];
      }
      {
        module = "Bluetooth";
        tool = "GenerateBluetooth";
        arguments = [ "uuid" "Declaration" "$OUT/DeclarationUUID.swift" ];
      }
      {
        module = "Bluetooth";
        tool = "GenerateBluetooth";
        arguments = [ "uuidMetadata" "$OUT/BluetoothUUIDMetadataNames.swift" ];
      }
    ];
  };
}
