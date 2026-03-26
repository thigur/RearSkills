// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.19;

contract Counter {
    uint256 public number;

    /**
     * @notice Increment the number by 1.
     */
    function increment() public {
        number++;
    }

    /**
     * @notice Set the number to a specific value.
     * @param newNumber The new value for the number.
     */
    function setNumber(uint256 newNumber) public {
        number = newNumber;
    }
}
