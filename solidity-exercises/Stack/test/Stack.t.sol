// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {Stack} from "../src/Stack.sol";

contract StackTest is Test {
    Stack stack;

    function setUp() public {
        stack = new Stack();
    }

    // Test 1: Initial state
    function testInitialIsEmpty() public {
        assertTrue(stack.isEmpty());
        (, uint256 count) = stack.getStack();
        assertEq(count, 0);
    }

    // Test 2: Push items and check count
    function testPush() public {
        stack.push(10);
        stack.push(20);

        (, uint256 count) = stack.getStack();
        assertEq(count, 2);
        assertFalse(stack.isEmpty());
    }

    // Test 3: Pop items (LIFO check)
    function testPop() public {
        stack.push(10);
        stack.push(20);
        stack.push(65);
        stack.push(42);

         (, uint256 count1) = stack.getStack();
        assertEq(count1, 4);
        
        stack.pop();
        (, uint256 count2) = stack.getStack();
        assertEq(count2, 3);

        stack.pop();
        stack.pop();
        stack.pop();
         (, uint256 count3) = stack.getStack();
        assertEq(count3, 0);
        assertTrue(stack.isEmpty());
    }

    // Test 4: Revert on pop empty
    function testPopEmptyRevert() public {
        vm.expectRevert("Stack is empty");
        stack.pop();
    }

    // Test 5: Take a Peek of the stack
    function testPeek() public {
        stack.push(76);
        stack.push(24);
        stack.push(45);

        (, uint256 count1) = stack.getStack();
        assertEq(count1, 3);

        // Assuming peek returns the last item (45)
        uint256 topItem = stack.peek();
        assertEq(topItem, 45);

        (, uint256 count2) = stack.getStack();
        assertEq(count2, 3); // Ensure peek does not change count
    }

    // Test 6: Revert on peek empty
    function testPeekEmptyRevert() public {
        vm.expectRevert("Stack is empty");
        stack.peek();
    }

    // Test 7: getStack to retrieve all items
    function testGetStack() public {
        stack.push(5);
        stack.push(9);
        stack.push(4);
        stack.push(1);
        stack.push(8);

        // call the helper that returns items and count
        (uint256[] memory items, uint256 count) = stack.getStack();
        assertEq(count, 5);
        assertEq(items.length, 5);
        assertEq(items[0], 5);
        assertEq(items[1], 9);
        assertEq(items[2], 4);
        assertEq(items[3], 1);
        assertEq(items[4], 8);

        // Pop some items and check getStack again
        stack.pop();
        stack.pop();
        stack.pop();
        (uint256[] memory itemsAfterPop, uint256 countAfterPop) = stack.getStack();
        assertEq(countAfterPop, 2);
        assertEq(itemsAfterPop.length, 2);
        assertEq(itemsAfterPop[0], 5);
        assertEq(itemsAfterPop[1], 9);
    }

    // Test 8: Check stack size after multiple operations
    function testStackSize() public {
        stack.push(3);
        stack.push(7);
        stack.push(2);

        uint256 size = stack.getStackSize();
        assertEq(size, 3);

        stack.pop();
        size = stack.getStackSize();
        assertEq(size, 2);

        stack.peek(); // Should not change size
        size = stack.getStackSize();
        assertEq(size, 2);
    }
}

