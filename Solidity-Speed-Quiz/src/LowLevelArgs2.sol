// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity 0.8.28;
 
 // Interface: Defining IRare allows Solidity to handle the encoding 
 // and error propagation automatically, making it cleaner and safer than raw cal
 interface IRare {
    function rare(uint256 x, uint256 y) external;
 }

contract LowLevelArgs2 {

    function main(address a, uint256 x, uint256 y) public {
        // call rare(x, y) using a low-level call
        // if the low level call reverts, revert also

        // bonus challenge: use an interface and a high 
        // level call to accomplish the same task

        // 1. Prepare the calldata using abi.encodeWithSignature
        // "rare(uint256, uint256)" matches the target function name and types
        // abi.encodeWithSignature("rare(uint256,uint256)", x, y): generates 
        // the 4-byte function selector along with the encoded arguments x and y
        bytes memory data = abi.encodeWithSignature("rare(uint256,uint256)", x, y);

        // 2. Perform the low-level call
        // a.call(data): Executes the raw call. It returns a boolean (success) indicating 
        // if the call succeeded or reverted, and bytes return data (which we ignore here)
        (bool success, ) = a.call(data);

        // 3. Revert if the call failed
        require(success, "Low-level call failed");
    }

        // --- Bonus Challenge: High-Level Call ---

        // 1. Define the interface (above....outside of contract)
        // 2. Implement high-level call
    function mainHighLevel(address a, uint256 x, uint256 y) public {
    
        // High-level calls automatically revert if the call fails
        IRare(a).rare(x, y);
    }
}