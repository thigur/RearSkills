// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity 0.8.28;

contract ViewContract {
    struct Point {
        uint256 x;
        uint256 y;
    }

    Point public s;

    constructor(uint256 x, uint256 y) {
        s = Point({x: x, y: y});
    }
}

contract ReadStruct {

    function main(address a) public view returns (uint256 x, uint256 y) {
        // read the struct from ViewContract and return the x and y values
        // in reversed order, i.e. x is y and y is x
        // do not redeclare the struct in this contract or 
        // reference it in ViewContract

        /*  
          a.staticcall(abi.encodeWithSignature("s()")): Since s is a public state 
          variable of a struct, Solidity auto-generates a getter function s() that 
          returns the individual members of the struct as a tuple
        */
        (bool success, bytes memory data) = a.staticcall(abi.encodeWithSignature("s()"));
        require(success, "Call to s() failed");

        /*
          abi.decode(data, (uint256, uint256)): We decode the raw bytes returned by the 
          staticcall into two uint256 values, satisfying the requirement not to 
          redeclare the Point struct.
        */
        (uint256 _x, uint256 _y) = abi.decode(data, (uint256, uint256));

        /*
          The values are returned reversed
        */
        return (_y, _x);
    }
}