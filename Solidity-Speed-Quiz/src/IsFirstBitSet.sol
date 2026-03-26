// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity 0.8.28;

contract IsFirstBitSet {

    function main(bytes32 x) public pure returns (bool) {
        // return true if the first bit is set
        // for example 0x000....0001 returns true
        // for example 0x000....0010 returns false

        // The mask for the most significant bit in a 32-byte (256 bit) value
        bytes32 mask = 0x0000000000000000000000000000000000000000000000000000000000000001;

        // Perform bitwise AND operation
        // if the result is non-zero, the bit was set
        return (x & mask) != bytes32(0);
    }
}
