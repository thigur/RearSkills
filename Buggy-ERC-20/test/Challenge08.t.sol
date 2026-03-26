// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/Challenge08.sol"; // Adjust path to your contract file

contract Challenge06Test is Test {
    Challenge08 public token;
    
    // Test accounts
    address public owner = address(1);
    address public userA = makeAddr("userA");
    address public userB = makeAddr("userB");
    address public spender = makeAddr("spender");
    uint256 constant INITIAL_SUPPLY = 1000000 * 10**18;

    function setUp() public {
        // Deploy contract as 'owner'
        vm.prank(owner);
        token = new Challenge08();
    }

    // --- Metadata & Deployment Tests ---

    function test1_Metadata() public {
        assertEq(token.name(), "BuggyToken8");
        assertEq(token.symbol(), "BUG8");
        assertEq(token.decimals(), 18);
        assertEq(token.contractOwner(), owner);
    }

    function test2_InitialSupplyMintedToOwner() public {
        assertEq(token.totalSupply(), INITIAL_SUPPLY);
        assertEq(token.balanceOf(owner), INITIAL_SUPPLY);
    }

    // --- Fuzz Testing ---
    /**
     * @dev Fuzzes transfer amounts to ensure balances always sum up.
     */
    function testFuzz7_Transfer(uint256 amount) public {
        uint256 ownerBalance = token.balanceOf(owner);
        vm.assume(amount <= ownerBalance && amount > 0);

        vm.prank(owner);
        token.transfer(userA, amount);

        assertEq(token.balanceOf(userA), amount);
        assertEq(token.balanceOf(owner), ownerBalance - amount);
    }

    // --- Logic Fix Verification ---
    function test8_SelfTransferDoesNotCorruptBalance() public {
        uint256 initialBalance = token.balanceOf(owner);
        vm.prank(owner);
        token.transfer(owner, 700);
        
        assertEq(token.balanceOf(owner), initialBalance);
    }

    //Test increaseAllowance and decreaseAllowance
    function test9_IncreaseAndDecreaseAllowance() public {
        uint256 initialAllowance = 500;
        uint256 increaseAmount = 300;
        uint256 decreaseAmount = 200;

        vm.prank(userA);
        token.approve(spender, 500);
        assertEq((token.allowance(userA, spender)), 500);
        
        // Increase
        vm.prank(userA);
        token.increaseAllowance(spender, increaseAmount);
        assertEq(token.allowance(userA, spender), initialAllowance + increaseAmount);

        // Decrease
        vm.prank(userA);
        token.decreaseAllowance(spender, decreaseAmount);
        assertEq(token.allowance(userA, spender), initialAllowance + increaseAmount - decreaseAmount);
        }

    function test10_RevertDecreaseAllowanceBelowZero() public {
        vm.prank(userA);
        token.approve(spender, 100);

        vm.prank(userA);
        vm.expectRevert(abi.encodeWithSelector(Challenge08.ERC20InsufficientAllowance.selector, spender, 100, 150));
        token.decreaseAllowance(spender,150);
    }

    /* 
        Test _spendAllowance (via transferFrom)
        verify it handles the "Infinite Allowance" (type(uint256).max)
        exception correctly
    */
    function test11_SpendAllowanceReducesRemaining() public {
        uint256 amount = 500;
        vm.prank(owner);
        token.transfer(userA, amount);

        vm.prank(userA);
        token.approve(spender, amount);
        assertEq(token.allowance(userA, spender), 500);

        // Spend part of it
        vm.prank(spender);
        token.transferFrom(userA, userB, 200);

        // verify userA balance reduced
        assertEq(token.balanceOf(userA), 300);

        // Verify internal _spendAllowance reduced in the mapping
        assertEq(token.allowance(userA, spender), 300);
    }

    function test12_InfiniteAllowanceDoesNotDecrease() public {
        uint256 infinite = type(uint256).max;
        
        vm.prank(owner);
        token.transfer(userA, 1000);
        
        vm.prank(userA);
        token.approve(spender, infinite);

        vm.prank(spender);
        token.transferFrom(userA, userB, 100);

        // If set to max, _spendAllowance should NOT decrease it
        assertEq(token.allowance(userA, spender), infinite);
    }

}
