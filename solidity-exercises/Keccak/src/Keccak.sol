// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.13;

contract Keccak {
    /**
     * In this exercise, the task is to return the correct keccak256 of 
     *any value passed into the keccak function
     */

    function keccak(uint256 x) external pure returns (bytes32) {
        //return keccak256(abi.encode(x));  //use of inefficient hashing mechanism; consider using inline assembly
        
        assembly {
            mstore(0x00, x) // Store the value of x at memory location 0x00
            let result := keccak256(0x00, 0x20) // Compute the keccak256 hash of the 32 bytes 
            //starting at memory location 0x00 and store the result in the variable "result"
            mstore(0x00, result) // Store the result at memory location 0x00
            return(0x00, 0x20) // Return the 32 bytes starting at memory location 0x00 
                                //(which contains the result)
        }
    }
}
