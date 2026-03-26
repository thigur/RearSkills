// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity 0.8.28;

contract NinetyNinePercent {
    function is99Percent(uint256 x, uint256 y) public pure returns (bool) {
        // assume y < (2^256 - 1) / 10_000
        // example: x = 990, y = 1000, return true
        // example: x = 989, y = 1000, return false
        // example: x = 4499, y = 4545 return false
        // example: x = 32999999999, y = 33333333333 return false

        // return true if x >= y * 0.99. But remember, Soliidty does not have floats.

        //check if x >= y * 0.99
        // Equivalent inter math: x * 100 = y * 99
        // Gien y < (2^255 -1) / 100, no overflow risk
        return (x * 100) >= (y * 99);
    }
}
