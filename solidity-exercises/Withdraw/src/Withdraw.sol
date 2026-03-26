// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.13;

contract Withdraw {
    /*
     * @notice make this contract able to receive ether from 
     * anyone and anyone can call withdraw below to withdraw all 
     * ether from it
    */

    // Allows the contract to receive Ether from any address
    receive() external payable {}

    // Fallback function to handle Ether sent with data
    fallback() external payable {}

    // Function to withdraw all Ether from the contract
    function withdraw() public {
        uint256 balance = address(this).balance; // Get the current balance of the contract
        require(balance > 0, "No Ether to withdraw"); // Ensure there is Ether to

        // Transfer the entire balance to the caller of the function
        (bool success, ) = msg.sender.call{value: balance}("");
        require(success, "Failed to withdraw Ether"); // Ensure the transfer was successful
    }

    // Helper function to check the current balance of the contract
    function getBalance() external view returns (uint256) {
        return address(this).balance; // Return the current balance of the contract
    }
}
