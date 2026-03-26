// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity 0.8.28;

contract Bytes {

    /**
     * @dev Returns a bytes array of length z containing values 0x00 
     * to (z-1)
     * z = 1 => 0x00
     * z = 2 => 0x0001
     * z = 3 => 0x000102
     */

    function main(uint8 z) public pure returns (bytes memory) {
        
        bytes memory result = new bytes(z);
        for (uint8 i = 0; i < z; i++) {
            result[i] = bytes1(uint8(i));
        }
        return result;
    }
}