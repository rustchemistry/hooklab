// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {IPoolManager} from "v4-core/interfaces/IPoolManager.sol";
import {Hooks} from "v4-core/libraries/Hooks.sol";
import {PoolKey} from "v4-core/types/PoolKey.sol";
import {PoolId, PoolIdLibrary} from "v4-core/types/PoolId.sol";
import {SwapParams} from "v4-core/types/PoolOperation.sol";
import {BeforeSwapDelta, BeforeSwapDeltaLibrary} from "v4-core/types/BeforeSwapDelta.sol";
import {BaseHook} from "../base/BaseHook.sol";
import {PoolAdmin} from "../base/PoolAdmin.sol";
import {ISwapLimitHook} from "../interfaces/ISwapLimitHook.sol";

/// @title SwapLimitHook
/// @notice Caps the specified amount of a single swap. 0 means no limit.
/// @dev The cap is per swap, not per transaction: a trader can split. It is in raw units of the
///      specified token, which differs between exact-input and exact-output swaps.
contract SwapLimitHook is BaseHook, PoolAdmin, ISwapLimitHook {
    using PoolIdLibrary for PoolKey;

    mapping(PoolId => uint256) public maxAmount;

    constructor(IPoolManager m) BaseHook(m) {}

    function getHookPermissions() public pure override returns (Hooks.Permissions memory p) {
        p.beforeInitialize = true;
        p.beforeSwap = true;
    }

    function setLimit(PoolId id, uint256 limit) external onlyPoolAdmin(id) {
        maxAmount[id] = limit;
        emit LimitSet(id, limit);
    }

    function _beforeInitialize(address sender, PoolKey calldata key, uint160) internal override returns (bytes4) {
        _setPoolAdmin(key.toId(), sender);
        return this.beforeInitialize.selector;
    }

    function _beforeSwap(address, PoolKey calldata key, SwapParams calldata params, bytes calldata)
        internal
        view
        override
        returns (bytes4, BeforeSwapDelta, uint24)
    {
        uint256 limit = maxAmount[key.toId()];
        int256 s = params.amountSpecified;
        uint256 amount = uint256(s < 0 ? -s : s);
        if (limit != 0 && amount > limit) revert SwapTooLarge(amount, limit);
        return (this.beforeSwap.selector, BeforeSwapDeltaLibrary.ZERO_DELTA, 0);
    }
}
