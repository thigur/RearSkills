// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/Challenge04.sol";

contract Challenge04Test is Test {
    Challenge04 public token;
    address public owner;
    address public alice = makeAddr("alice");
    address public bob = makeAddr("bob");

    function setUp() public {
        owner = address(this); // The test contract is the owner
        token = new Challenge04();
    }

    // --- Core ERC20 Tests ---

    function testInitialSupply() public {
        assertEq(token.totalSupply(), 1000000 * 10 ** 18);
        assertEq(token.balanceOf(owner), 1000000 * 10 ** 18);
    }

    function testTransfer() public {
        uint256 amount = 100 ether;
        token.transfer(alice, amount);
        assertEq(token.balanceOf(alice), amount);
    }

    // --- Security Tests (Access Control & Pause) ---

    function testOnlyOwnerCanPause() public {
        vm.prank(alice); // Next call will be from Alice
        vm.expectRevert("Challenge4: caller is not owner");
        token.pause();
    }

    function testPausePreventsTransfers() public {
        token.pause();
        vm.expectRevert("Challenge4: paused");
        token.transfer(owner, 10 ether);
    }

    /**
     * @dev This specifically tests the fix for the vulnerability where 
     * transferFrom could previously bypass the pause state.
     */
    function testPausePreventsTransferFrom() public {
        uint256 amount = 50 ether;
        token.transfer(alice, amount);
        
        // Alice approves Bob
        vm.prank(alice);
        token.approve(bob, amount);

        // Owner pauses the contract
        token.pause();

        // Bob tries to use transferFrom; it MUST revert now
        vm.prank(bob);
        vm.expectRevert("Challenge4: paused");
        token.transferFrom(alice, bob, amount);
    }

    // --- Ownership Tests ---

    function testTransferOwnership() public {
        token.transferOwnership(alice);
        assertEq(token.owner(), alice);

        // Original owner should no longer be able to pause
        vm.expectRevert("Challenge4: caller is not owner");
        token.pause();
    }
}
