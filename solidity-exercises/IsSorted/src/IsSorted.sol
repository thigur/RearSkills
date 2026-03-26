// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.13;

contract IsSorted {
    /**
     * The goal of this exercise is to return true if the members of "arr" is sorted (in ascending order) or false if its not.
     */
    function isSorted(uint256[] calldata arr) public pure returns (bool) {
        //An empty array or an array with one element is considered sorted
        if (arr.length <= 1) {
            return true;
        }
        //Check if each element is less than or equal to the next one
        for (uint256 i = 0; i < arr.length - 1; i++) {
            if (arr[i] > arr[i + 1]) {
                return false;   //If any element is greater than the next one, it's not sorted
            }
        }
        return true;  //If all elements are in order, it is sorted
    }
}
