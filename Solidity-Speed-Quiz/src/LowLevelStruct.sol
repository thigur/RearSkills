// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity 0.8.28;


interface IPointProvider {
    struct Point {
        uint256 x;
        uint256 y;
    }

    function point() external view returns (Point memory);
}

contract LowLevelStruct {
    function main(address a) public returns (uint256 x, uint256 y) {
        // call function "point()" on address a
        // do not use an interface
        // point() returns a struct with two uint256 fields, i.e. 
        // struct Point {
        //     uint256 x;
        //     uint256 y;
        // }
        // return the two fields
        // revert if the low level call reverts

        // bonus challenge: use an interface and a high level call to accomplish the same task

        // Perform low-level call to point()
        (bool success, bytes memory data) = a.call(abi.encodeWithSignature("point()"));

        // Revert if the low-level call reverts
        require(success, "Low-level call failed");

        // Decode the returned struct (two uint256 fields)
        (x, y) = abi.decode(data, (uint256, uint256));


        // Bonus High-level call to accomplish the same task
        IPointProvider.Point memory p = IPointProvider(a).point();
        return (p.x, p.y);
    }
}