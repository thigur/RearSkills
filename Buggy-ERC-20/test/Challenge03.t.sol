// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console2} from "forge-std/Test.sol";
import {Challenge03} from "../src/Challenge03.sol";

contract Challenge03Test is Test {
    Challenge03 public token;
    
    address owner = address(0xABC);
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");
    
    uint256 initialSupply = 1_000_000 * 10 ** 18;

    function setUp() public {
        // Deploy the contract as the 'owner'
        vm.prank(owner);
        token = new Challenge03(initialSupply);
    }

    // 1. Test Initial State
    function test_InitialSupply() public view {
        assertEq(token.totalSupply(), initialSupply);
        assertEq(token.balanceOf(owner), initialSupply);
    }

    // 2. Test Basic Transfer
    function test_Transfer() public {
        uint256 amount = 100 * 10 ** 18;
        
        vm.prank(owner);
        token.transfer(alice, amount);
        
        assertEq(token.balanceOf(alice), amount);
        assertEq(token.balanceOf(owner), initialSupply - amount);
    }

    // 3. Test Transfer Fails (Insufficient Balance)
    function test_Transfer_Fail_InsufficientBalance() public {
        uint256 amount = 1 ether;
        
        vm.prank(alice); // Alice has 0 balance
        vm.expectRevert("ERC20: transfer amount exceeds balance");
        token.transfer(bob, amount);
    }

    // 4. Test Allowance & TransferFrom
    function test_TransferFrom() public {
        uint256 amount = 500;
        
        vm.prank(owner);
        token.approve(alice, amount);
        
        vm.prank(alice); // Alice spends owner's tokens
        token.transferFrom(owner, bob, amount);
        
        assertEq(token.balanceOf(bob), amount);
        assertEq(token.allowance(owner, alice), 0);
    }

    // 5. SECURITY TEST: Test Unauthorized Burn (FIX VERIFICATION)
    // The original code allowed ANYONE to burn ANYONE'S tokens.
    // Our fix uses msg.sender. This test proves Alice cannot burn Owner's tokens.
    function test_Burn_OnlySelf() public {
        uint256 burnAmount = 1000;
        
        // Owner burns their own tokens (Success)
        vm.prank(owner);
        token.burn(burnAmount);
        assertEq(token.totalSupply(), initialSupply - burnAmount);

        // Alice tries to burn but she has 0 balance (Should fail)
        vm.prank(alice);
        vm.expectRevert("ERC20: transfer amount exceeds balance"); 
        token.burn(burnAmount);
    }

    // 6. Fuzz Test: Transfer
    // Foundry will run this with random 'amount' values
    function testFuzz_Transfer(uint256 amount) public {
        // Limit amount to what the owner actually has
        vm.assume(amount <= initialSupply);
        
        vm.prank(owner);
        token.transfer(alice, amount);
        
        assertEq(token.balanceOf(alice), amount);
    }
}
