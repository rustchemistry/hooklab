// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Script, console2} from "forge-std/Script.sol";
import {HookMiner} from "v4-periphery-test/shared/HookMiner.sol";

/// @notice Mines a CREATE2 salt so the hook lands on an address with the right permission bits,
///         then deploys it through the deterministic deployer.
abstract contract HookDeployer is Script {
    error DeployFailed();

    function _deploy(uint160 flags, bytes memory creationCode, bytes memory args) internal returns (address) {
        (address expected, bytes32 salt) = HookMiner.find(CREATE2_FACTORY, flags, creationCode, args);
        vm.broadcast();
        (bool ok,) = CREATE2_FACTORY.call(abi.encodePacked(salt, creationCode, args));
        if (!ok || expected.code.length == 0) revert DeployFailed();
        console2.log("hook deployed at", expected);
        return expected;
    }
}
