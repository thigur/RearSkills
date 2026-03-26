// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/Challenge05.sol"; // Adjust path to your contract file

contract Challenge05Test is Test {
    Challenge05 public token;
    
    // Test accounts
    address owner = address(0x1);
    address alice = address(0x2);
    address bob = address(0x3);
    uint256 constant INITIAL_SUPPLY = 1000000 * 10**18;

    function setUp() public {
        // Deploy contract as 'owner'
        vm.prank(owner);
        token = new Challenge05();
    }

    // --- Metadata & Deployment Tests ---

    function test_Metadata() public {
        assertEq(token.name(), "BuggyToken5");
        assertEq(token.symbol(), "BUG5");
        assertEq(token.DECIMALS(), 18);
    }

    function test_InitialSupplyMintedToOwner() public {
        assertEq(token.totalSupply(), INITIAL_SUPPLY);
        assertEq(token.balanceOf(owner), INITIAL_SUPPLY);
    }

    // --- Transfer Tests ---

    function test_Transfer() public {
        uint256 amount = 500 * 10**18;
        
        vm.prank(owner);
        bool success = token.transfer(alice, amount);
        
        assertTrue(success);
        assertEq(token.balanceOf(alice), amount);
        assertEq(token.balanceOf(owner), INITIAL_SUPPLY - amount);
    }

    function test_TransferRevertInsufficientBalance() public {
        vm.prank(alice); // Alice has 0 tokens
        vm.expectRevert("Challenge5: insufficient balance");
        token.transfer(bob, 1);
    }

    function test_TransferRevertZeroAddress() public {
        vm.prank(owner);
        vm.expectRevert("Challenge5: transfer to zero address");
        token.transfer(address(0), 100);
    }

    // --- Allowance & Approve Tests ---

    function test_Approve() public {
        uint256 amount = 1000 * 10**18;
        
        vm.prank(owner);
        bool success = token.approve(alice, amount);
        
        assertTrue(success);
        assertEq(token.allowance(owner, alice), amount);
    }

    function test_TransferFrom() public {
        uint256 amount = 500 * 10**18;
        
        // Owner approves Alice to spend 500
        vm.prank(owner);
        token.approve(alice, amount);
        
        // Alice transfers from Owner to Bob
        vm.prank(alice);
        bool success = token.transferFrom(owner, bob, amount);
        
        assertTrue(success);
        assertEq(token.balanceOf(bob), amount);
        assertEq(token.allowance(owner, alice), 0);
    }

    function test_TransferFromInfiniteAllowance() public {
        // Standard ERC20 behavior: type(uint256).max doesn't decrease
        vm.prank(owner);
        token.approve(alice, type(uint256).max);
        
        vm.prank(alice);
        token.transferFrom(owner, bob, 100);
        
        assertEq(token.allowance(owner, alice), type(uint256).max);
    }

    function test_TransferFromRevertInsufficientAllowance() public {
        vm.prank(owner);
        token.approve(alice, 100);
        
        vm.prank(alice);
        vm.expectRevert("Challenge5: insufficient allowance");
        token.transferFrom(owner, bob, 101);
    }

    // --- Fuzz Testing (Foundry Power Feature) ---

    function testFuzz_Transfer(uint256 amount) public {
        // Bound amount to what the owner actually has
        amount = bound(amount, 0, INITIAL_SUPPLY);
        
        vm.prank(owner);
        token.transfer(alice, amount);
        
        assertEq(token.balanceOf(alice), amount);
        assertEq(token.balanceOf(owner), INITIAL_SUPPLY - amount);
    }

    // --- Event Testing ---

    function test_TransferEvent() public {
        vm.expectEmit(true, true, false, true);
        // Expect: Transfer(from, to, value)
        emit Challenge05.Transfer(owner, alice, 100);
        
        vm.prank(owner);
        token.transfer(alice, 100);
    }
}
