// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {PoolId} from "v4-core/types/PoolId.sol";

interface ISwapLimitHook {
    error SwapTooLarge(uint256 amount, uint256 limit);

    event LimitSet(PoolId indexed id, uint256 limit);

    function setLimit(PoolId id, uint256 limit) external;
    function maxAmount(PoolId id) external view returns (uint256);
}
