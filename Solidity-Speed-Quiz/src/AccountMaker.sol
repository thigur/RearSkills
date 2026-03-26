// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity 0.8.28;

contract Account2 {
    address immutable owner;

    constructor(address _owner) payable {
        owner = _owner;
    }

    function withdraw() external {
        require(msg.sender == owner, "Not owner");
        (bool ok, ) = owner.call{value: address(this).balance}("");
        require(ok);
    }
}

contract AccountMaker {

    function makeAccount(address owner) external payable returns (address) {
        // use create2 to create an account with the owner address
        // the salt should be the owner address, ensuring one account per owner
        // the value sent to them should be msg.value
        bytes32 salt = keccak256(abi.encodePacked(owner));

        // Bytecode of Account2 with constructor argument
        bytes memory bytecode = abi.encodePacked(
            type(Account2).creationCode,
            abi.encode(owner)
        );

        address predictedAddress;

        assembly {
            // If no code exists at the predicted address, deploy it
            if iszero(extcodesize(predictedAddress)) {
                let addr := create2(0, add(bytecode, 0x20), mload(bytecode), salt)
                    if iszero(addr) { 
                        revert(0, 0) 
                    }
            }
        }
        return predictedAddress;
    }
}
