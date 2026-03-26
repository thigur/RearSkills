// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.13;

contract ReducingPayout {
    /*
        This exercise assumes you know how block.timestamp works.
        1. This contract has 1 ether in it, each second that goes by, the amount that
           can be withdrawn by the caller goes from 100% to 0% as 24 hours passes.
        2. Implement your logic in `withdraw` function.
        Hint: 1 second deducts 0.0011574% from the current %.
    */

    uint256 public constant DURATION = 24 hours;
    uint256 public immutable START_TIME;
    uint256 public initialBalance;
    bool public withdrawn;

    constructor() payable {
        require(msg.value == 1 ether, "Must initialize with 1 ether");
        START_TIME = block.timestamp;
        initialBalance = msg.value;
    }

    /**
     * @dev Calculates and withdraws the decaying amount.
     */
function withdraw() external {
        require(!withdrawn, "Already withdrawn");
        
        uint256 elapsed = block.timestamp - START_TIME;
        uint256 amountToWithdraw;

        if (elapsed >= DURATION) {
            amountToWithdraw = 0;
        } else {
            // Amount = Initial * (Remaining Time / Total Duration)
            amountToWithdraw = (initialBalance * (DURATION - elapsed)) / DURATION;
        }

        withdrawn = true;
        
        if (amountToWithdraw > 0) {
            (bool success, ) = msg.sender.call{value: amountToWithdraw}("");
            require(success, "Transfer failed");
        }
    }

    // Allow contract to receive more ether if needed, 
    // though initialBalance logic is fixed to 1 ether per prompt.
    receive() external payable {}
    fallback() external payable {}
}
