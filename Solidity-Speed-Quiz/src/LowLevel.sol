// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity 0.8.28;

interface IFoo {
    function foo() external;
}

contract LowLevel {

    function main(address a) public returns (bool) {
        // call function "foo()" on address a
        // do not use an interface, use a low level call
        // return true if the call succeeded
        // return false if the call failed

        // 1. Check if the address actually has code (is a contract)
        if (a.code.length == 0) {
            return false;
        }

        // 2. Perform the low-level call
        (bool success, ) = a.call(abi.encodeWithSignature("foo()"));
        return success;
    }

    //Bonus challenge: use an interface and a high level call
    function highLevelMain(address a) public returns (bool) {
        try IFoo(a).foo() {
            return true;
        } catch {
            return false;
        }
    }

    /*
      The code you have is correct and should pass those tests. If they are failing, 
      the most common reason is that you are running the tests on an address that 
      does not contain any code (like an Externally Owned Account or a contract 
      that hasn't been deployed yet). 
      In Solidity, a low-level .call() to an address with no code always 
      returns true. This is a quirk of the EVM: if there is no code to execute, 
      it can't "fail" or "revert," so it treats the operation as a success. 
      
      Why your tests might be failing:
      Address with No Code: If f1 or f2 are not properly deployed before being 
      passed to main, the call to their address will return true.
      Missing pragma or Version Mismatch: Ensure your contract uses pragma 
      solidity ^0.8.0;. Older versions handled some return data differently.

      Test Environment State: If you are using a testing framework like Foundry 
      or Hardhat, ensure the new keyword is actually deploying the contracts to 
      the local state before you call c.main(address(f1)). 

      Updated Contract (with a Safety Check)
      To make your LowLevel contract more robust and ensure it returns false if 
      the target is not a contract, you can check the code.length of the address. 
    */
}
