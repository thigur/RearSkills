// SPDX-License-Identifier: CC-BY-NC-SA-4.0

/// ██████╗ ██╗  ██╗ █████╗ ██╗     ██╗     ███████╗███╗   ██╗ ██████╗ ███████╗
/// ██╔════╝██║  ██║██╔══██╗██║     ██║     ██╔════╝████╗  ██║██╔════╝ ██╔════╝
/// ██║     ███████║███████║██║     ██║     █████╗  ██╔██╗ ██║██║  ███╗█████╗  
/// ██║     ██╔══██║██╔══██║██║     ██║     ██╔══╝  ██║╚██╗██║██║   ██║██╔══╝  
/// ╚██████╗██║  ██║██║  ██║███████╗███████╗███████╗██║ ╚████║╚██████╔╝███████╗
/// ╚═════╝╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝╚══════╝╚══════╝╚═╝  ╚═══╝ ╚═════╝ ╚══════╝
                                                                           
/// ██████╗ ██████╗                                                           
/// ██╔═████╗╚════██╗                                                          
/// ██║██╔██║ █████╔╝                                                          
/// ████╔╝██║ ╚═══██╗                                                          
/// ╚██████╔╝██████╔╝                                                          
/// ╚═════╝ ╚═════╝                                                           
                                                                           


pragma solidity >=0.8.28;

contract Challenge03 {

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    string public name;
    string public symbol;
    uint256 private _totalSupply;

    mapping(address => uint256) private _balances;

    //The State: A mapping to track who can spend what.
    mapping(address => mapping(address => uint256)) private _allowances;

    constructor(uint256 initialSupply) {
        name = "BuggyToken3";
        symbol = "BUG3";
        _mint(msg.sender, initialSupply);
    }

    ///////////////////////
    /* Public Functions */
    ///////////////////////

    // The Public Entry (approve): The function users call from their wallets.
    function approve(address spender, uint256 amount) public returns (bool) {
        // msg.sender is the owner of the tokens
        _approve(msg.sender, spender, amount);
        return true;
    }

    function transfer(address to, uint256 value) external returns (bool) {
        _transfer(msg.sender, to, value);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) public returns (bool) {
        _spendAllowance(from, msg.sender, amount);
        _transfer(from, to, amount);
        return true;
    }

    function burn(uint256 value) public {
        _burn(msg.sender, value);
    }

    /**
    * @dev Destroys `value` tokens from `account`, deducting 
    * from the caller's allowance.
    */
    function burnFrom(address account, uint256 value) public virtual {
        _spendAllowance(account, msg.sender, value);
        _burn(account, value);
    }

    /////////////////////////
    /* INTERNAL CORE LOGIC */
    /////////////////////////
    
    function _update(address from, address to, uint256 value) internal virtual {
        if (from == address(0)) {
            // Minting: increase total supply
            _totalSupply += value;
        } else {
            uint256 fromBalance = _balances[from];
            if (fromBalance < value) {
                revert("ERC20: transfer amount exceeds balance");
            }
            unchecked {
                // Overflow not possible: value <= fromBalance
                _balances[from] = fromBalance - value;
            }
        }

        if (to == address(0)) {
            // Burning: decrease total supply
            unchecked {
                // Overflow not possible: value <= totalSupply or value <+ fromBalance
                _totalSupply -= value;
            } 
        } else {
            // Overflow not possible: balance + value is at most totalsupply
            unchecked { _balances[to] += value; }
        }
        emit Transfer(from, to, value);
    }

    /*
      The _transfer function is a common internal function used in Solidity 
      (specifically in OpenZeppelin's ERC20 implementation) to handle the core 
      logic of moving tokens between addresses.

      Visibility (internal): It can only be called from within the contract 
      itself or by contracts that inherit from it. It is not accessible to 
      external users or other contracts directly.

      Purpose: It centralizes transfer logic to ensure that security 
      checks (like balance verification and zero-address prevention) are applied 
      consistently for both transfer and transferFrom
    */
    function _transfer(address from, address to, uint256 value) internal {
        require(from != address(0), "Transfer from zero address");        
        require(to != address(0), "Transfer to zero address");
        _update(from,to, value);
    }

    /*
        Internal Functionality: It is an internal (internal) function, meaning 
        it cannot be called directly from outside the contract. It must be called 
        by another public or external function within the same contract.

        Updating Balances: It increases the mapping balance of a specific 
        address: balanceOf[address] += amount.

        Updating Total Supply: It increases the totalSupply of the token, 
        ensuring accurate tracking of the total token supply.

        Emitting Events: It emits the Transfer(address(0), account, amount) event, 
        which is essential for scanners (like Etherscan) to track the creation of 
        new tokens.

        Common Use Cases:
        1. Initial Supply: Minting the entire supply in the constructor when 
           the contract is deployed.
        2.  Minting Rewards: Creating new tokens to reward users (e.g., miners or 
            liquidity providers) in a separate mint function.

    */
    function _mint(address account, uint256 value) internal {
        require(account != address(0), "ERC20: mint to the zero address");
        _update(address(0), account, value);
    }

    /**
    * @dev Destroys `value` tokens from the caller.
    */
    function _burn(address account, uint256 value) internal {
        require(account != address(0), "ERC20: Burn from zero address");
        _update(account, address(0), value);
    }

    ///////////////////////
    /* Helper Functions */
    ///////////////////////

    /**
    * @dev Sets `value` as the allowance of `spender` over the `owner` s tokens.
    * Internal Helper (_approve): Updates the mapping and emits the event.
    */
    /*
     * The standard 'approve' implementation is vulnerable to a known race 
     * condition. If a user wants to change an existing allowance from 
     * 100 to 50, a malicious spender could potentially front-run the transaction 
     * to spend the 100 and then spend the new 50.
     * To mitigate this, many developers also include "increaseAllowance" and 
     * "decreaseAllowance" functions, which modify the current value rather 
     * than overwriting it.
    */
    function _approve(address owner, address spender, uint256 value) internal virtual {
        require(owner != address(0), "ERC20: approve from the zero address");
        require(spender != address(0), "ERC20: approve to the zero address");

        _allowances[owner][spender] = value;
        emit Approval(owner, spender, value);
    }

    function _spendAllowance(address tokenOwner, address spender, uint256 value) internal {
        uint256 currentAllowance = _allowances[tokenOwner][spender];
        /*
          Checks if the allowance is "infinite." In many DeFi protocols, users set 
          an allowance to the maximum possible value (2^256 - 1) to avoid repeated 
          "approve" transactions. If it is infinite, the contract skips updating 
          the allowance to save gas.
        */
        if (currentAllowance != type(uint256).max) {
            require(currentAllowance >= value, "Challenge3: insufficient allowance");
            unchecked {
                _approve(tokenOwner, spender, currentAllowance - value);
            }
        }
    }

    ///////////////////////
    /*   View Functions  */
    ///////////////////////

    function allowance(address owner, address spender) public view returns (uint256) {
        return _allowances[owner][spender];
    }

    function balanceOf(address account) public view returns (uint256) {
        return _balances[account];
    }

    function totalSupply() public view returns (uint256) {
        return _totalSupply;
    }
}
