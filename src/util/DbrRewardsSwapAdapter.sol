// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import {AeroDbrSwap} from "src/util/AeroDbrSwap.sol";

/// @notice Sells claimed DBR for DOLA on behalf of the Ethereum DBR Rewards Helper.
/// @dev Activate with setCurvePool(adapter, 0, 1, 2). Claims requesting INV revert atomically.
contract DbrRewardsSwapAdapter is AeroDbrSwap {
    address public constant REWARDS_HELPER = 0x3363Ad5780316Fd5180Bb9F34297B533fb9cB335;
    address public constant INV = 0x41D5D79431A913C4aE7d69a668ecdfE5fF9DFB68;

    /// @dev DbrHelper checks all three coins during setup, even when INV sales are disabled.
    function coins(uint256 index) public pure override returns (address) {
        if (index == 2) return INV;
        return super.coins(index);
    }

    function exchange(uint256 i, uint256 j, uint256 amountIn, uint256 minOut, address receiver)
        external
        returns (uint256)
    {
        if (msg.sender != REWARDS_HELPER) revert UnauthorizedCaller();
        if (i != 1 || j != 0) revert UnsupportedPair();
        return _swap(DBR, DOLA, amountIn, minOut, receiver);
    }
}
