// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {PoolId} from "v4-core/types/PoolId.sol";

/// @title PoolAdmin
/// @notice One admin per pool: whoever called `PoolManager.initialize`.
/// @dev If a periphery contract initializes the pool, that contract becomes the admin. Initialize
///      directly from the address that should be in charge.
abstract contract PoolAdmin {
    error NotPoolAdmin();

    event PoolAdminSet(PoolId indexed id, address indexed admin);

    mapping(PoolId => address) public poolAdmin;

    modifier onlyPoolAdmin(PoolId id) {
        if (msg.sender != poolAdmin[id]) revert NotPoolAdmin();
        _;
    }

    function _setPoolAdmin(PoolId id, address admin) internal {
        poolAdmin[id] = admin;
        emit PoolAdminSet(id, admin);
    }

    function transferPoolAdmin(PoolId id, address admin) external onlyPoolAdmin(id) {
        _setPoolAdmin(id, admin);
    }
}
