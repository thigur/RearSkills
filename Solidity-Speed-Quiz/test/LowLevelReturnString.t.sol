// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity 0.8.28;

import {Test, console} from "forge-std/Test.sol";
import {LowLevelReturnString, HighLevelReturnString} from "../src/LowLevelReturnString.sol";

contract Baz1 {
    function baz() public pure returns (string memory) {
        return "Hello, World!";
    }
}

contract Baz2 {
    function baz() public pure returns (string memory) {
        return "Goodbye, World!";
    }
}

contract Baz3 {
    //function baz() public pure returns (string memory) {
    function baz() public pure {
        require(2 == 3);
    }
}

contract Baz4 {
    function baz() public pure returns (string memory) {
        return "Hello Ash!";
    }
}

contract Baz5 {
    function baz() public pure returns (string memory) {
        return "Goodbye, Ashy!";
    }
}



contract LowLevelReturnStringTest is Test {

    LowLevelReturnString c;
    HighLevelReturnString d;

    function setUp() public {
        c = new LowLevelReturnString();
        d = new HighLevelReturnString();
    }

    function test_LowLevelReturn1() public {
        Baz1 b = new Baz1();
        string memory result = c.main(address(b));
        assertEq(result, "Hello, World!");
    }

    function test_LowLevelReturn2() public {
        Baz2 b = new Baz2();
        string memory result = c.main(address(b));
        assertEq(result, "Goodbye, World!");
    }
    
    function test_LowLevelReturn3() public {
        Baz3 b = new Baz3();
        string memory result = c.main(address(b));
        assertEq(result, "");
    }

    /*  High-level tests */

       function test_HighLevelReturn4() public {
        Baz4 b = new Baz4();
        string memory result = d.main(address(b));
        assertEq(result, "Hello Ash!");
    }

    function test_HighLevelReturn5() public {
        Baz5 b = new Baz5();
        string memory result = d.main(address(b));
        assertEq(result, "Goodbye, Ashy!");
    }
    
    function test_HighLevelReturn6() public {
        Baz3 b = new Baz3();
        string memory result = d.main(address(b));
        assertEq(result, "");
    }
}

