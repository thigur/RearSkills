// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.28;

contract BasicBank {

    // Mapping to track user balances
    mapping (address => uint) private balances;

    // Events to log deposits and withdrawals
    event Deposit(address indexed user, uint256 amount);
    event Withdrawal(address indexed user, uint256 amount);

    /**
    * @notice deposit ether into the contract
    * @dev it should work properly when called multiple times
     */
    function addEther() public payable {
        //require(msg.value > 0, "Deposit amount must be greater than zero.");
        
        // Update the user's balance
        balances[msg.sender] += msg.value;

        //Emit the deposit event
        //emit Deposit(msg.sender, msg.value);
    }

    /**
    * @notice used to withdraw ether from the contract
    * (No restriction on withdrawals)
    * @param amount The amount of ether to withdraw
    */
    function removeEther(uint256 amount) external payable {
        //if( amount <= balances[msg.sender]) {
            balances[msg.sender] -= amount;
            payable(msg.sender).transfer(amount);
        //}
    }
}
