// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {Super} from "../src/Super.sol";

contract SuperTest is Test {
    Super public superr;

    function setUp() public {
        superr = new Super();
    }

    function testGetGreetings() external {
        string memory greetings = superr.getGreetings();

        assertEq(
            greetings,
            "Hello World!",
            "expected greetings to be Hello World!"
        );
    }
}
