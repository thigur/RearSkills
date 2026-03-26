// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity 0.8.28;

    // 2. Bonus Chanllenge: High-level call implementation
    // First, define the interface
    interface IRare {
        function rare(uint256 x) external;
    }
    
contract LowLevelArgs1 {

    // call rare(x) using a low-level call
    // if the low level call reverts, revert also
    function main(address a, uint256 x) public {
        // abi.encodeWithSignature packs the function name and 
        // types with the arguments
        (bool success, ) = a.call(abi.encodeWithSignature("rare(uint256)", x));

        // if the low level call reverts, revert also
        require(success, "Low-level call to rare(x) failed");
    }

    // bonus challenge: use an interface and a high level call 
    //to accomplish the same task
    function mainHighLevel(address a, uint256 x) public {
        // High-level call automatically reverts if the subcall reverts
        // The IRare(a).rare(x) method is the preferred, safe way to interact
        // with other contracts in Solidity
        IRare(a).rare(x);
    }
}