// SPDX-License-Identifier: MIT
pragma solidity 0.8.2;

interface IGbdamScope1 {
    function isAssetRightTokenRegistered(uint64 assetRightTokenID)
        external
        view
        returns (bool);
}
