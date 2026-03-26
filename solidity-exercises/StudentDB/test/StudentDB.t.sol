// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {StudentDB} from "../src/StudentDB.sol";

contract StudentDBTest is Test {
    StudentDB public studentDb;

    function setUp() public {
        studentDb = new StudentDB();
    }

    function testGetEntireStruct() public {
        StudentDB.Student memory data = studentDb.getEntireStruct();
        assertEq(data.name, "John", "expected name to be John");
        assertEq(data.age, 12, "expected age to be 12");
    }
}
