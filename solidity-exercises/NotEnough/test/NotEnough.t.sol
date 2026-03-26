// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {Vm} from "forge-std/Vm.sol";
import {NotEnough} from "../src/NotEnough.sol";

contract NotEnoughTest is Test {
    NotEnough public notEnough;

    function setUp() public {
        notEnough = new NotEnough();
    }

    function testPrintNumWithFive() public {
        vm.expectRevert();
        notEnough.largeEnough(5);

        vm.expectRevert();
        notEnough.largeEnough(10);

        notEnough.largeEnough(11);
    }
}
