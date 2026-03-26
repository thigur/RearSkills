// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.13;

contract PriceIsRight {
    /*
     * @dev Function reverts unless exactly 1 ether is sent as value 
     * in the function call
    */

    function buy() external payable {
        require(msg.value == 1 ether, "Must send exactly 1 ether");
    }
}
