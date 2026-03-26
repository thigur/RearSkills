// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity 0.8.28;

    // This contract must be deployed first, and its
    // address passed to LowlevelReturnUint.
interface IHighLevelReturnUint {

    function bar() external pure returns (uint256);
}

contract LowLevelReturnUint {

    function main(address a) public returns (uint256 result) {
        // call function "bar()" on address a
        // do not use an interface
        // return the return value of the call

        // bonus challenge: use an interface and a high level 
        //call to accomplish the same task

        // Encode the function call data for 'bar()'
        bytes memory data = abi.encodeWithSignature("bar()");

        // Issue the low-level call. It returns a success flag
        // and raw bytes memory data.
        (bool success, bytes memory returnData) = a.call(data);

        // Check for success an that enough data was returned for a uint256 (32 bytes)
        require(success, "Call to bar() failed");
        require(returnData.length >= 32, "Not enough return data");

        //uint256 result;
        // Decode the returned bytes into a uint256
        // This assembly block efficiently loads the 32 bytes of memeory into the
        // result variable
        assembly {
            result := mload(add(returnData, 0x20))
        }
    }
}

contract HighLevelReturnUint {

    function mainHighLevelReturnUint(address a) public pure returns (uint256 result) {
        //1. Define the interface (above)
        
        //2. Cast the address to the interface type
        IHighLevelReturnUint highLevelReturnUint = IHighLevelReturnUint(a);

        // 3. Make the high-level call. The Solidity compiler handles encoding,
        // decoding and revert checks automatially.
        result = highLevelReturnUint.bar();

        return result;
    }
}