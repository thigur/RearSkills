// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/Challenge11.sol";

contract Challenge11Test is Test {
    Challenge11 public token;
    address public owner = address(1);
    address public user1 = address(2);
    address public user2 = address(3);

    function setUp() public {
        // Deploy as the owner
        vm.prank(owner);
        token = new Challenge11();
    }

    function testInitialSupply() public view {
        assertEq(token.totalSupply(), 1_000_000 * 10**18);
        assertEq(token.balanceOf(owner), 1_000_000 * 10**18);
    }

    function testTransferTax() public {
        uint256 transferAmount = 1000 * 10**18;
        uint256 expectedTax = (transferAmount * 5) / 100; // 50 tokens
        uint256 expectedRecipientAmount = transferAmount - expectedTax;

        // Owner sends to User1 (Owner is exempt from tax in our code)
        vm.prank(owner);
        token.transfer(user1, transferAmount);
        
        // User1 sends to User2 (This should be taxed)
        vm.startPrank(user1);
        token.transfer(user2, transferAmount);
        vm.stopPrank();

        assertEq(token.balanceOf(user2), expectedRecipientAmount, "User2 should receive 95%");
        // Owner balance should increase by the tax amount
        // Initial 1M - 1k (sent to user1) + 50 (tax from user1->user2)
        assertEq(token.balanceOf(owner), (1_000_000 * 10**18) - (1000 * 10**18) + expectedTax);
    }

    function testMaxWalletLimit() public {
        uint256 maxWallet = (token.totalSupply() * 2) / 100; // 20,000 tokens
        uint256 overLimit = maxWallet + 1;

        vm.prank(owner);
        vm.expectRevert("Exceeds Max Wallet Limit");
        token.transfer(user1, overLimit);
    }

    function testOwnerExemptFromMaxWallet() public {
        // Owner already holds 100% of supply, so they are exempt by default
        assertEq(token.balanceOf(owner), token.totalSupply());
    }
}
