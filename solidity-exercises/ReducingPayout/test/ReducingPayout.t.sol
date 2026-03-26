// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {ReducingPayout} from "../src/ReducingPayout.sol";

contract ReducingPayoutTest is Test {
    ReducingPayout public reducingPayout;
    address payable user = payable(address(0x123));

    function setUp() public {
        vm.warp(0);
        // Deploy with 1 ether
        reducingPayout = new ReducingPayout{value: 1 ether}();
    }

    function test_WithdrawImmediate() public {
        // At 0 seconds elapsed, should get ~100%
        uint256 initialBalance = user.balance;
        vm.prank(user);
        reducingPayout.withdraw();
        assertEq(user.balance - initialBalance, 1 ether);
    }

    function testWithdrawAfter2Hours() external {
        vm.startPrank(address(0xbed));

        vm.warp(block.timestamp + 2 hours);
        uint256 amountExpected = block.timestamp >= 86400
            ? 0
            : 1 ether - ((block.timestamp * 0.0011574 ether) / 100);

        reducingPayout.withdraw();

        if (
            address(0xbed).balance <= amountExpected &&
            address(0xbed).balance > amountExpected - 0.000001 ether
        ) {
            assertFalse(false);
        } else {
            assertFalse(true);
        }

        vm.stopPrank();
    }

    function testWithdraw1After10Minutes() external {
        vm.startPrank(address(0xbed));

        vm.warp(block.timestamp + 10 minutes);
        // At 10 minutes
        uint256 amountExpected = block.timestamp >= 86400
            ? 0
            : 1 ether - ((block.timestamp * 0.0011574 ether) / 100);

        reducingPayout.withdraw();

        if (
            address(0xbed).balance <= amountExpected &&
            address(0xbed).balance > amountExpected - 0.000001 ether
        ) {
            assertFalse(false);
        } else {
            assertFalse(true);
        }

        vm.stopPrank();
    }

    function testWithdrawAfter6Hours() external {
        vm.startPrank(address(0xbed));

        vm.warp(block.timestamp + 6 hours);
        // At 6 hours
        uint256 amountExpected = block.timestamp >= 86400
            ? 0
            : 1 ether - ((block.timestamp * 0.0011574 ether) / 100);

        reducingPayout.withdraw();

        if (
            address(0xbed).balance <= amountExpected &&
            address(0xbed).balance > 0.70 ether  //Almost 3/4 is available
        ) {
            assertFalse(false);
        } else {
            assertFalse(true);
        }

        vm.stopPrank();
    }
    function test_WithdrawAfter12Hours() public {
        // At 12 hours, should get 0.5 ether
        vm.warp(block.timestamp + 12 hours);
        
        uint256 initialBalance = user.balance;
        vm.prank(user);
        reducingPayout.withdraw();
        
        assertEq(user.balance - initialBalance, 0.5 ether);
    }

    function testWithdrawAfter24Hours() external {
        // At 24 hours, should get 0
        vm.warp(block.timestamp + 24 hours);

        uint256 initialBalance = user.balance;
        vm.prank(user);
        reducingPayout.withdraw();

        assertEq(user.balance - initialBalance, 0);
    }

    function testCannotWithdrawTwice() public {
        vm.prank(user);
        reducingPayout.withdraw();

        vm.expectRevert("Already withdrawn");
        vm.prank(user);
        reducingPayout.withdraw();
    }

}
