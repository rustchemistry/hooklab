// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {PoolId} from "v4-core/types/PoolId.sol";

interface ISwapCounterHook {
    function swapCount(PoolId id) external view returns (uint256);
    function addCount(PoolId id) external view returns (uint256);
    function removeCount(PoolId id) external view returns (uint256);
}
