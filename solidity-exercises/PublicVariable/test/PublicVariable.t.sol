// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {PublicVariable} from "../src/PublicVariable.sol";

contract PublicVariableTest is Test {
    PublicVariable public publicVariable;

    function setUp() public {
        publicVariable = new PublicVariable();
    }

    function testMagicNumber() external {
        assertEq(
            publicVariable.number(),
            42,
            "expected publicVariable.number() to return 42"
        );
    }
}
