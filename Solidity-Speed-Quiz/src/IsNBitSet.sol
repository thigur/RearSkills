// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity 0.8.28;

contract IsNBitSet {
    function main(bytes32 x, uint256 n) public pure returns (bool) {
        // return true if the nth bit is set
        // 000....0001 with n = 0 returns true
        // 000....0001 with n = 1 returns false
        // 000....0010 with n = 1 returns true

        //return (x & (bytes32(0x01) << n)) != 0;

        // Ensure the position is within the valid range (0 to 256 for bytes32/uint256)
        require (n < 256, "Bit position out of range");

        // Cast bytes32 to uint256
        uint256 xInt = uint256(x);

        // Perform bitwise operations
        //1. Right shift the value by 'n' positions
        //2. Perform bitwise AND with 1 (0...01)
        //3. if the result is 1, the bit is set.

        return ((xInt >> n) & 1) == 1;
    }
}
