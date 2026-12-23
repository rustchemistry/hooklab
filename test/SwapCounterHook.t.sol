// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {IHooks} from "v4-core/interfaces/IHooks.sol";
import {Hooks} from "v4-core/libraries/Hooks.sol";
import {PoolKey} from "v4-core/types/PoolKey.sol";
import {PoolId, PoolIdLibrary} from "v4-core/types/PoolId.sol";
import {HookTest} from "./utils/HookTest.sol";
import {SwapCounterHook} from "../src/hooks/SwapCounterHook.sol";
import {BalanceDelta} from "v4-core/types/BalanceDelta.sol";
import {BaseHook} from "../src/base/BaseHook.sol";

contract SwapCounterHookTest is HookTest {
    using PoolIdLibrary for PoolKey;

    SwapCounterHook hook;
    PoolId id;

    function setUp() public override {
        super.setUp();
        uint160 flags = Hooks.AFTER_ADD_LIQUIDITY_FLAG | Hooks.AFTER_REMOVE_LIQUIDITY_FLAG | Hooks.AFTER_SWAP_FLAG;
        hook = SwapCounterHook(deployHook("SwapCounterHook.sol", abi.encode(manager), flags));
        key = newPool(address(hook), false);
        id = key.toId();
    }

    function test_countsSwaps() public {
        swap(key, true, -1e15, ZERO_BYTES);
        swap(key, false, -1e15, ZERO_BYTES);
        assertEq(hook.swapCount(id), 2);
    }

    function test_countsLiquidityChanges() public {
        assertEq(hook.addCount(id), 1);
        modifyLiquidityRouter.modifyLiquidity(key, REMOVE_LIQUIDITY_PARAMS, ZERO_BYTES);
        assertEq(hook.removeCount(id), 1);
    }

    function test_onlyPoolManagerCanCall() public {
        vm.expectRevert(BaseHook.NotPoolManager.selector);
        hook.afterSwap(address(this), key, SWAP_PARAMS, toDelta(), ZERO_BYTES);
    }

    function toDelta() private pure returns (BalanceDelta) {
        return BalanceDelta.wrap(0);
    }
}
