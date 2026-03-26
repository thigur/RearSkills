// SPDX-License-Identifier: AGPL-3.0-only
pragma solidity 0.8.28;

contract NoDelegateCall {
    // your code here
    // hint: https://www.rareskills.io/post/nodelegatecall

    address immutable private originalAddress;

    constructor() {
        originalAddress = address(this);
    }

    modifier noDelegateCall() {
        require(address(this) == originalAddress, "No Delegate Call");
        _;
    }
    function meaningOfLifeAndEverything() public noDelegateCall returns (uint256 fourtyTwo) {
        // This function is only reachable if called directly (CALL/STATICCALL)
        // this function should be callable, but not delegatecallable
        return 42;
    }
}