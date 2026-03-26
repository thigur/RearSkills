// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.13;

contract IdiotBettingGame {
    /*
        This exercise assumes you know how block.timestamp works.
        - Whoever deposits the most ether into a contract wins all the ether if no-one 
          else deposits after an hour.
        1. `bet` function allows users to depsit ether into the contract. 
           If the deposit is higher than the previous highest deposit, the endTime is 
           updated by current time + 1 hour, the highest deposit and winner are updated.
        2. `claimPrize` function can only be called by the winner after the betting 
           period has ended. It transfers the entire balance of the contract to the winner.
    */
    address payable public richestBettor;
    uint256 public highestBet;
    uint256 public endTime;
    uint256 constant BETTING_DURATION = 1 hours;
    uint256 public totalAmdountBet = 0;

    event NewLeader(address indexed player, uint256 amount);
    event WinnerClaimed(address indexed winner, uint256 amount);

    constructor() {
        richestBettor = payable(msg.sender);
        endTime = block.timestamp + BETTING_DURATION;
    }

    function bet() public payable {
        //Game must still be active
        require(block.timestamp < endTime, "Betting period has ended");
        if(highestBet == 0 || msg.value > highestBet) {
            richestBettor = payable(msg.sender);
            highestBet = msg.value;
            endTime = block.timestamp + BETTING_DURATION;
            emit NewLeader(msg.sender, msg.value);
        }
        totalAmdountBet += msg.value;
    }

    function claimPrize() public {
        require(block.timestamp >= endTime, "Betting period is still active");
        require(msg.sender == richestBettor, "Only the winner can claim the prize");

        (bool success, ) = richestBettor.call{value: totalAmdountBet}("");
        require(success, "Transfer failed");
        emit WinnerClaimed(richestBettor, totalAmdountBet);
    }
}
