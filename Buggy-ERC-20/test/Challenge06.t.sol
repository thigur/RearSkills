// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/Challenge06.sol"; // Adjust path to your contract file

contract Challenge06Test is Test {
    Challenge06 public token;
    
    // Test accounts
    address public owner = address(1);
    address public userA = makeAddr("userA");
    address public userB = makeAddr("userB");
    address public spender = makeAddr("spender");
    uint256 constant INITIAL_SUPPLY = 1000000 * 10**18;

    function setUp() public {
        // Deploy contract as 'owner'
        vm.prank(owner);
        token = new Challenge06();
    }

    // --- Metadata & Deployment Tests ---

    function test1_Metadata() public {
        assertEq(token.name(), "BuggyToken6");
        assertEq(token.symbol(), "BUG6");
        assertEq(token.DECIMALS(), 18);
        assertEq(token.contractOwner(), owner);
    }

    function test2_InitialSupplyMintedToOwner() public {
        assertEq(token.totalSupply(), INITIAL_SUPPLY);
        assertEq(token.balanceOf(owner), INITIAL_SUPPLY);
    }

    // --- Blacklist Logic Tests ---
    function test3_OwnerCanBlacklist() public {
        vm.prank(owner);
        token.addToBlacklist(userA);
        assertTrue(token.blacklist(userA));

        vm.prank(owner);
        token.removeFromBlacklist(userA);
        assertFalse(token.blacklist(userA));
    }

    function test4_NonOwnerCannotBlacklist() public {
        vm.prank(userA);
        vm.expectRevert(Challenge06.Unauthorized.selector);
        token.addToBlacklist(userB);
    }

    function test5_RevertWhenSenderIsBlacklisted() public {
        vm.prank(owner);
        token.addToBlacklist(userA);

        vm.prank(userA);
        vm.expectRevert(abi.encodeWithSelector(Challenge06.ActionRestricted.selector, userA));
        token.transfer(userB, 100);
    }

    /**
     * @dev Tests the critical fix: A blacklisted user cannot have their 
     * funds moved by an authorized spender.
     */
    function test6_RevertTransferFromWhenOwnerIsBlacklisted() public {
        // 1. Give userA tokens and approve spender
        vm.prank(owner);
        token.transfer(userA, 1000);
        vm.prank(userA);
        token.approve(spender, 500);

        // 2. Blacklist the fund owner (userA)
        vm.prank(owner);
        token.addToBlacklist(userA);

        // 3. Spender tries to move userA's funds
        vm.prank(spender);
        vm.expectRevert(abi.encodeWithSelector(Challenge06.ActionRestricted.selector, userA));
        token.transferFrom(userA, userB, 100);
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

    /*
        This Test PASSES with or without the if (from == to ) 
        in Challenger06.sol line No. 150, _transfer function.

        Reasoning...
        You're absolutely right. In Solidity 0.8.x, the 
        test_SelfTransferDoesNotCorruptBalance() will pass even without that 
        explicit check because of how the language handles state updates in a 
        single transaction.

        Why it passes anyway:
        In your _transfer logic:
        1. uint256 fromBalance = _balances[from]; (Reads current balance into memory)
        2. _balances[from] = fromBalance - value; (Updates state)
        3. _balances[to] += value; (Updates state again)
        When from == to, step 3 simply adds the value back to the same slot that
         was just decremented in step 2. Since 0.8.x has built-in overflow/underflow 
         checks, the math stays sound, and the final state is correct

        test passes because modern Solidity is "safe by default," but the if 
        statement is a gas optimization rather than a "fix" for a breaking bug.
        
        "if (from == to) return;" is still a best practice:
    */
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
        vm.expectRevert(abi.encodeWithSelector(Challenge06.ERC20InsufficientAllowance.selector, spender, 100, 150));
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
