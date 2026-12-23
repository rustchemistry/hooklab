// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Hooks} from "v4-core/libraries/Hooks.sol";
import {IPoolManager} from "v4-core/interfaces/IPoolManager.sol";
import {HookDeployer} from "./base/HookDeployer.sol";
import {SwapCounterHook} from "../src/hooks/SwapCounterHook.sol";

/// Env: POOL_MANAGER
contract DeploySwapCounterHook is HookDeployer {
    function run() external returns (address) {
        bytes memory args = abi.encode(IPoolManager(vm.envAddress("POOL_MANAGER")));
        uint160 flags =
            uint160(Hooks.AFTER_ADD_LIQUIDITY_FLAG | Hooks.AFTER_REMOVE_LIQUIDITY_FLAG | Hooks.AFTER_SWAP_FLAG);
        return _deploy(flags, type(SwapCounterHook).creationCode, args);
    }
}
