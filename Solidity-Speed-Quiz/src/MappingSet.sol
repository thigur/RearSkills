// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity 0.8.28;

library StorageSetLib {
    // increments the value at a specific key by 1
    function increment(mapping(uint256 => uint256) storage _map, uint256 _key) internal {
        _map[_key] += 1;
    }

    // Specific function to increment key 3
    function increment3(mapping(uint256 => uint256) storage _map) internal {
        // Option 1: Call increment
         increment(_map, 3);
        // Option 2: Direct increment 
       // _map[3] += 1;
    }
}

contract MappingSet {

    mapping(uint256 => uint256) public m;

    using StorageSetLib for mapping(uint256 => uint256);

    function main() public {
        // Calling the library function via 'using for'
        m.increment3();
    }
}