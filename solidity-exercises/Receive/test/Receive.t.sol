// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {Receive} from "../src/Receive.sol";

contract DonationsTest is Test {
    Receive public _receive;

    function setUp() public {
        _receive = new Receive();
    }

    function testDonate() external {
        vm.deal(address(this), 3 ether);
        (bool success, ) = address(_receive).call{value: 3 ether}("");
        require(success, "Send ether failed");
        assertEq(
            address(_receive).balance,
            3 ether,
            "expected balance of Receive contract to be 3 ether"
        );
    }
}
