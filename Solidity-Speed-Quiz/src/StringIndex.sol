// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity 0.8.28;

contract StringIndex {

    /**
     * @dev A function to return a specific character from a string (as a string).
     * This demonstrates how to work with individual bytes.
     * @param str The input string.
     * @param index The index of the character to return.
     * @return The character at the specified index.
     * assume str only consists of ascii characters
     */

    function main(string memory str, uint256 index) public pure returns (string memory) {

        bytes memory strBytes = bytes(str);
        require(index < strBytes.length, "Index out of bounds");

        bytes1 charByte = strBytes[index];

        // Convert the single byte back to a string for returning
        bytes memory singleByteArray = new bytes(1);
        singleByteArray[0] = charByte;
        return string(singleByteArray);
    } 
}