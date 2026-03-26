// SPDX-License-Identifier: CC-BY-NC-SA-4.0

/// ███████╗██████╗  ██████╗██████╗  ██████╗     ██████╗ ██╗   ██╗ ██████╗ ███████╗
/// ██╔════╝██╔══██╗██╔════╝╚════██╗██╔═████╗    ██╔══██╗██║   ██║██╔════╝ ██╔════╝
/// █████╗  ██████╔╝██║      █████╔╝██║██╔██║    ██████╔╝██║   ██║██║  ███╗███████╗
/// ██╔══╝  ██╔══██╗██║     ██╔═══╝ ████╔╝██║    ██╔══██╗██║   ██║██║   ██║╚════██║
/// ███████╗██║  ██║╚██████╗███████╗╚██████╔╝    ██████╔╝╚██████╔╝╚██████╔╝███████║
/// ╚══════╝╚═╝  ╚═╝ ╚═════╝╚══════╝ ╚═════╝     ╚═════╝  ╚═════╝  ╚═════╝ ╚══════╝

pragma solidity ^0.8.28;

contract Challlenge01 {

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    string private _name;
    string private _symbol;

    address private immutable _owner;  // The boss
    uint256 private _totalSupply;

    mapping(address => uint256) private _balances;
    mapping(address => mapping(address => uint256)) private _allowances;

    //Custom Errors
    error InsufficientBalance(address sender, uint256 balance, uint256 needed);
    error InvalidSender(address sender);
    error InvalidReceiver(address receiver);
    error InsufficientAllowance(address spender, uint256 allowance, uint256 needed);
    error InvalidApprover(address approver);
    error InvalidSpender(address spender);

    modifier onlyOwner() {
        if (msg.sender != _owner){
            revert("Unauthorized.");
        }
        _;
    }
    /* Did this contract have a constructor ???  */
    constructor(string memory name_, string memory symbol_, uint256 initialSupply_) {
        _name = name_;
        _symbol = symbol_;
        _owner = msg.sender;  // Set deployer as owner
        // Added initial mint so the contract isn't empty
        if (initialSupply_ > 0) {
            _mint(msg.sender, 1_000_000 ether);
        }
    }

    // --- Standard ERC-20 Functions ---

    function name() public view virtual returns (string memory) { return _name; }
    function symbol() public view virtual returns (string memory) { return _symbol; }
    function totalSupply() public view virtual returns (uint256) { return _totalSupply; }
    function balanceOf(address account) public view virtual returns (uint256) { return _balances[account]; }

    function transfer(address to, uint256 value) public returns (bool) {
        address owner = msg.sender;
        _transfer(owner, to, value);
        return true;
    }

    /* Looks good */
    function allowance(
        address owner, 
        address spender
        ) public view virtual returns (uint256) {
        return _allowances[owner][spender];
    }

    function approve(address spender, uint256 value) public returns (bool) {
        address owner = msg.sender;
        _approve(owner, spender, value);
        return true;
    }

    function transferFrom(
        address from, 
        address to, 
        uint256 value
        ) 
          public virtual returns (bool) 
        {
            //address spender = msg.sender;
            _spendAllowance(from, to, value);
            _transfer(from, to, value);
            return true;
    }

    /*
        Critical: Missing Balance Deduction (_transfer): The _transfer function 
        increases the recipient's balance (_balances[to] += value;) 
        but fails to decrease the sender's balance (_balances[from] -= value;). 
        This allows for unlimited token generation, essentially a "free money" bug.

        The Bug: _balances[from] -= value; is missing.
        Result: Every time someone sends tokens, the total supply effectively 
        increases because tokens are created out of thin air for the 
        receiver while the sender keeps theirs.
    */
    function _transfer(address from, address to, uint256 value) internal virtual {
        if (from == address(0)) revert InvalidSender(from);
        if (to == address(0)) revert InvalidReceiver(to);

        uint256 fromBalance = _balances[from];
        if (fromBalance < value) revert InsufficientBalance(from, fromBalance, value);

        /* Fix: Subtract from sender */
        unchecked {
            _balances[from] -= fromBalance - value;   // Decrease senders balance
        }
        _balances[to] += value;

        emit Transfer(from, to, value);
    }

    function _approve(address owner, address spender, uint256 value) internal virtual {
        if (owner == address(0)) revert InvalidApprover(owner);
        if (spender == address(0)) revert InvalidSpender(spender);

        _allowances[owner][spender] = value;
        emit Approval(owner, spender, value);
    }

    function _spendAllowance(address owner, address spender, uint256 value) internal {
        uint256 currentAllowance = allowance(owner, spender);
        if (currentAllowance != type(uint256).max) {
            if (currentAllowance < value) revert InsufficientAllowance(spender, currentAllowance, value);
            unchecked {
                _approve(owner, spender, currentAllowance - value);
            }
        }
    }

    /* Looks O.k */
    function _mint(address account, uint256 value) internal virtual {
        if (account == address(0)) revert InvalidReceiver(account);
        _totalSupply += value;
        _balances[account] += value;
        emit Transfer(address(0), account, value);
    }

    /* 
        Logical: Unsafe Burn Balance Check (_burn):
         _balances[account] = accountBalance - value; is not checked for 
         underflow, though the if-statement above prevents it, it's best 
         practice to use unchecked blocks or safe math 
         (inherent in Solidity 0.8+) to be explicit.

         Slither (dead-code)  Challlenge01._burn(address,uint256) 
         (src/Challenge01.sol#151-162) is never used and should be removed
    */
    // function _burn(address account, uint256 value) internal virtual {
    //     if (account == address(0)) revert InvalidSender(account);

    //     uint256 accountBalance = _balances[account];
    //     if (accountBalance < value) revert InsufficientBalance(account, accountBalance, value);

    //     unchecked {
    //         _balances[account] = accountBalance - value;
    //     }
    //     _totalSupply -= value;
    //     emit Transfer(account, address(0), value);
    // }
}
