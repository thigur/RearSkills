// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.13;

contract CodeSize {
    /**
     * The challenge is to create a contract whose runtime
     * code (bytecode) size is greater than 1kb but less
     * than 4kb
     */
   
    uint256[] public dataArray;
    string public statusMessage = "Initial status";

    event ItemAdded(uint256 index, uint256 value);
    event StatusUpdated(string newStatus);

    constructor() {
        // Adding some initial data and complexity in the constructor 
        // to slightly increase deploy size
        for (uint256 i = 0; i < 50; i++) {
            dataArray.push(i);
        }
        statusMessage = "Contract deployed and initialized";
    }

    // Function to add an item to the array
    function addItem(uint256 _value) public {
        dataArray.push(_value);
        emit ItemAdded(dataArray.length - 1, _value);
    }

    // Function to update the status message, using a custom error for size optimization
    error EmptyStatus();
    function updateStatus(string memory _newMessage) public {
        if(bytes(_newMessage).length == 0) revert EmptyStatus();
        statusMessage = _newMessage;
        emit StatusUpdated(_newMessage);
    }

    // A view function with some internal calculations to add opcodes
    function getSumOfArray() public view returns (uint256 sum) {
        for (uint256 i = 0; i < dataArray.length; i++) {
            sum += dataArray[i];
        }
    }

    // Another function with logic to add bytecode size
    function complexCalculation(uint256 a, uint256 b) public pure returns (uint256 result) {
        result = (a * b) + (a / (b == 0 ? 1 : b)) - (a % (b == 0 ? 1 : b));
        // More complex logic can be added here
    }
    
    // A few more functions to increase size
    function getValueAtIndex(uint256 _index) public view returns (uint256) {
        require(_index < dataArray.length, "Index out of bounds");
        return dataArray[_index];
    }

    function clearData() public {
        delete dataArray;
        statusMessage = "Data cleared";
    }
    
    function checkSize() public view returns (uint256 currentSize) {
        // This function will return 0 during deployment, as the code is not yet stored
        // After deployment, you can use web3.eth.getCode(address) to check the size.
        // The size on chain will be the runtime code size.
        assembly {
            currentSize := extcodesize(address())
        }
    }
}
