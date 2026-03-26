// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity 0.8.28;

contract SelfCall {

    bool public success;
    function main() public {
        /* 
          call me() on this contract. Think outside the box! 
          You can only write code here, no creating external contracts
          or modifying other parts of this contract
        */

       /*   this.me();   */

       // or  this Low-level call with coustom gas control

       /*
        Context: Using address(this).call changes the msg.sender in the 
        target function to the contract's address. If you were to use 
        delegatecall instead, msg.sender would remain the original caller, 
        which would fail your require check. 
       */

       (bool successCall, ) = 
       address(this).call{gas: 50000}
       (abi.encodeWithSignature("me()"));

       require(successCall, "External call failed");
    }

    function me() external {
        require(msg.sender == address(this), "not self");
        success = true;
    }
}