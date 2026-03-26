// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.13;

contract Receive {
    // solidity smart contracts cannot receive
    // ether by default. They need a receive
    // function. See here:
    // https://docs.soliditylang.org/en/v0.8.17/contracts.html#receive-ether-function

    event Received(address sender, uint256 amount);

    // Function to handle plain Ether transfers
    receive() external payable {
        // Keep the logic minimal to avoid running out of gas
        emit Received(msg.sender, msg.value);
    }
    
    // Fallback function is still needed to handle calls with data 
    // that don't match any other function
    fallback() external payable {
        // Optional: can also handle Ether, but receive() has priority 
        // for empty calldata
    }
}
