// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Test} from "forge-std/Test.sol";
import {Deployers} from "@uniswap/v4-core/test/utils/Deployers.sol";
import {IHooks} from "v4-core/interfaces/IHooks.sol";
import {CustomRevert} from "v4-core/libraries/CustomRevert.sol";
import {Hooks} from "v4-core/libraries/Hooks.sol";
import {LPFeeLibrary} from "v4-core/libraries/LPFeeLibrary.sol";
import {PoolKey} from "v4-core/types/PoolKey.sol";

/// Shared setup: a fresh PoolManager, two tokens, and helpers to deploy a hook and its pool.
abstract contract HookTest is Test, Deployers {
    function setUp() public virtual {
        deployFreshManagerAndRouters();
        deployMintAndApprove2Currencies();
    }

    /// Puts `artifact` at an address whose low bits equal `flags`.
    function deployHook(string memory artifact, bytes memory args, uint160 flags) internal returns (address hook) {
        hook = address(flags | (uint160(0x4444) << 144));
        deployCodeTo(artifact, args, hook);
    }

    /// A pool at price 1 with the standard test liquidity.
    function newPool(address hook, bool dynamicFee) internal returns (PoolKey memory k) {
        uint24 fee = dynamicFee ? LPFeeLibrary.DYNAMIC_FEE_FLAG : 3000;
        (k,) = initPoolAndAddLiquidity(currency0, currency1, IHooks(hook), fee, SQRT_PRICE_1_1);
    }

    /// The PoolManager wraps hook reverts; this expects the exact inner error.
    function expectHookRevert(address hook, bytes4 callback, bytes memory reason) internal {
        vm.expectRevert(
            abi.encodeWithSelector(
                CustomRevert.WrappedError.selector,
                hook,
                callback,
                reason,
                abi.encodeWithSelector(Hooks.HookCallFailed.selector)
            )
        );
    }
}
