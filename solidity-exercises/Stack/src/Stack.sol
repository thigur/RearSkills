// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.13;

contract Stack {
    /*
        This exercise assumes you understand what a stack is and know how to manipulate it.
        1. Implement a stack using an array `stack` with the following functions:
            a. `push` function appends a new value to the end of the array.
            b. `peek` function returns the last element of the array without removing it, 
               but first checks if the stack is not empty.
            c. `pop` function returns the last element of the array and removes it from 
               the stack, but also checks if the stack is not empty.
            d. `size` function returns the length of the array, which corresponds to
               the number of elements in the stack.
            e. `getStack` function returns the stack.
    */

    struct StackStruct {
        uint[] items;
        uint256 count;
    }

    StackStruct public myStack;

    function push(uint256 item) external {
        myStack.items.push(item);   // Add item to the stack
        myStack.count++;         // Manually manage count
    }

    function pop() external {
        require(!isEmpty(), "Stack is empty"); // Check if stack is not empty
        myStack.items.pop(); // Remove the last item from the stack
        myStack.count--; // Decrement count
    }

    function peek() public view returns (uint256) {
        require(!isEmpty(), "Stack is empty");
        return myStack.items[myStack.count - 1];
    }

    function isEmpty() public view returns (bool) {
        // Alternatively, use the internall array's built-in length
        //return myStack.items.length == 0; // Check if the stack is empty
        return myStack.count == 0; // Check if the stack is empty
    }

    function getStackSize() public view returns (uint256) {
        return myStack.count; // Return the count of items in the stack
    }   

    // Helper Function to return entire stack (items + count)
    function getStack() external view returns (uint[] memory items, uint256 count) {
        return (myStack.items, myStack.count);
    }

}
