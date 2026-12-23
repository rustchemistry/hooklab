// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {IHooks} from "v4-core/interfaces/IHooks.sol";
import {Hooks} from "v4-core/libraries/Hooks.sol";
import {PoolKey} from "v4-core/types/PoolKey.sol";
import {PoolId, PoolIdLibrary} from "v4-core/types/PoolId.sol";
import {HookTest} from "./utils/HookTest.sol";
import {SwapLimitHook} from "../src/hooks/SwapLimitHook.sol";
import {PoolAdmin} from "../src/base/PoolAdmin.sol";
import {ISwapLimitHook} from "../src/interfaces/ISwapLimitHook.sol";

contract SwapLimitHookTest is HookTest {
    using PoolIdLibrary for PoolKey;

    SwapLimitHook hook;
    PoolId id;

    function setUp() public override {
        super.setUp();
        uint160 flags = Hooks.BEFORE_INITIALIZE_FLAG | Hooks.BEFORE_SWAP_FLAG;
        hook = SwapLimitHook(deployHook("SwapLimitHook.sol", abi.encode(manager), flags));
        key = newPool(address(hook), false);
        id = key.toId();
    }

    function test_noLimitByDefault() public {
        swap(key, true, -1e16, ZERO_BYTES);
    }

    function test_limitBlocksLargeSwap() public {
        hook.setLimit(id, 1e15);
        swap(key, true, -1e15, ZERO_BYTES);
        expectHookRevert(
            address(hook),
            IHooks.beforeSwap.selector,
            abi.encodeWithSelector(ISwapLimitHook.SwapTooLarge.selector, 1e15 + 1, 1e15)
        );
        swap(key, true, -(1e15 + 1), ZERO_BYTES);
    }

    function test_onlyAdminSetsLimit() public {
        vm.prank(address(0xbeef));
        vm.expectRevert(PoolAdmin.NotPoolAdmin.selector);
        hook.setLimit(id, 1);
    }

    function test_adminCanBeTransferred() public {
        hook.transferPoolAdmin(id, address(0xbeef));
        vm.prank(address(0xbeef));
        hook.setLimit(id, 5);
        assertEq(hook.maxAmount(id), 5);
    }
}
