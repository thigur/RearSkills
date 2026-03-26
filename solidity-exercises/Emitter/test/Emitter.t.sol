// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.17;

import {Test} from "forge-std/Test.sol";
import {Vm} from "forge-std/Vm.sol";
import {Emitter} from "../src/Emitter.sol";

contract EmitterTest is Test {
    Emitter public emitter;
    event Trigger(address, uint256);

    function setUp() public {
        emitter = new Emitter();
    }

    function testEmitterEvent() public {
        vm.expectEmit(true, true, false, false);
        emit Trigger(msg.sender, 20);
        emitter.emitEvent(msg.sender, 20);
    }
}
