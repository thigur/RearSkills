// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title Challenge11
 * @dev Re-implementation using OpenZeppelin standards.
 * Decimals are set to 18 by default in OpenZeppelin's ERC20.
 */
contract Challenge11 is ERC20, Ownable {

    /**
     * @dev Constructor that gives msg.sender all of existing tokens.
     * OpenZeppelin's Ownable requires an initial owner address in 0.8.20+.
     */
    constructor() ERC20("BuggyToken11", "BUG11") Ownable(msg.sender) {
        // Mints 1,000,000 tokens with 18 decimals
        _mint(msg.sender, 1_000_000 * 10**decimals());
    }

    /**
     * @dev Example of an owner-only function using the Ownable modifier.
     * This allows the owner to mint more tokens if needed.
     */
    function mint(address to, uint256 amount) public onlyOwner {
        _mint(to, amount);
    }

    /**
     * @dev Example of an owner-only function to burn tokens.
     */
    function burn(address from, uint256 amount) public onlyOwner {
        _burn(from, amount);
    }
}