// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import {AeroDbrSwap} from "src/util/AeroDbrSwap.sol";

/// @notice Sells claimed DBR for DOLA on behalf of the Ethereum DBR Rewards Helper.
/// @dev Activate with setCurvePool(adapter, 0, 1, 2). Claims requesting INV revert atomically.
contract DbrRewardsSwapAdapter is AeroDbrSwap {
    error UnauthorizedCaller();
    error UnsupportedPair();
    error InvalidReceiver();
    error InvalidAmount();

    address public constant REWARDS_HELPER = 0x3363Ad5780316Fd5180Bb9F34297B533fb9cB335;
    address public constant INV = 0x41D5D79431A913C4aE7d69a668ecdfE5fF9DFB68;

    /// @dev DbrHelper checks all three coins during setup, even when INV sales are disabled.
    function coins(uint256 index) external pure returns (address) {
        if (index == 0) return DOLA;
        if (index == 1) return DBR;
        if (index == 2) return INV;
        revert UnsupportedPair();
    }

    function exchange(uint256 i, uint256 j, uint256 amountIn, uint256 minOut, address receiver)
        external
        returns (uint256)
    {
        if (msg.sender != REWARDS_HELPER) revert UnauthorizedCaller();
        if (i != 1 || j != 0) revert UnsupportedPair();
        if (amountIn == 0 || minOut == 0) revert InvalidAmount();
        if (receiver == address(0) || receiver == address(this)) revert InvalidReceiver();
        return _swap(DBR, DOLA, amountIn, minOut, receiver);
    }
}
