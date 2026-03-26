// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity 0.8.28;

// Interfacr for high-level call
interface IBaz {
    // Strings must be marked as 'memory' or 'calldata' in the
    // return statement
    function baz() external returns (string memory);
}

contract LowLevelReturnString {
    function main(address a) public returns (string memory) {
        // call function "baz()" on address 'a'
        // do not use an interface
        // baz() returns a string. Return the string.
        // However, if baz reverts, return an empty string 

        // bonus challenge: use an interface and a high level call 
        // to accomplish the same task

        // 1. Encode the function call to baz()
        bytes memory payload = abi.encodeWithSignature("baz()");

        // 2. Perform the Low-level call
        (bool success, bytes memory returnData) = a.call(payload);
        
        // Check if the call was successful
        if (!success) {
            // If the call reverted, return an empty string
            return "";
        }
        // 3. Decode the returned bytes into a 'string memeory'
        // (string memory result) = abi.decode(returndata, (string)); or just return
        // return result;
        return abi.decode(returnData, (string));
    }
}

contract HighLevelReturnString {
    function main(address a) public returns (string memory) {
        // call function "baz()" on address a
        // do not use an interface
        // baz() returns a string. Return the string.
        // However, if baz reverts, return an empty string 

        // bonus challenge: use an interface and a high level call 
        // to accomplish the same task

        // Returns the string directly using the interface definition
        try IBaz(a).baz() returns (string memory result) {
            // If the call is successful, return result
            return result;
        } catch {
            // If the call reverts or fails for any other reason,
            // return an empty string
            return "";
        }
    }
}
