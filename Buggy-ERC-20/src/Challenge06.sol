// SPDX-License-Identifier: CC-BY-NC-SA-4.0

/// ██████╗ ██╗  ██╗ █████╗ ██╗     ██╗     ███████╗███╗   ██╗ ██████╗ ███████╗
/// ██╔════╝██║  ██║██╔══██╗██║     ██║     ██╔════╝████╗  ██║██╔════╝ ██╔════╝
/// ██║     ███████║███████║██║     ██║     █████╗  ██╔██╗ ██║██║  ███╗█████╗  
/// ██║     ██╔══██║██╔══██║██║     ██║     ██╔══╝  ██║╚██╗██║██║   ██║██╔══╝  
/// ╚██████╗██║  ██║██║  ██║███████╗███████╗███████╗██║ ╚████║╚██████╔╝███████╗
/// ╚═════╝╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝╚══════╝╚══════╝╚═╝  ╚═══╝ ╚═════╝ ╚══════╝
                                                                           
/// ██████╗  ██████╗                                                          
/// ██╔═████╗██╔════╝                                                          
/// ██║██╔██║███████╗                                                          
/// ████╔╝██║██╔═══██╗                                                         
/// ╚██████╔╝╚██████╔╝                                                         
/// ╚═════╝  ╚═════╝                                                          
                                                                           
pragma solidity ^0.8.28;

contract Challenge06 {
    
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    event Blacklisted(address indexed account);
    event Unblacklisted(address indexed account);
    event OwnershipTransfered(address indexed owner, address indexed newOwner);    

    error ERC20InsufficientBalance(address sender, uint256 balance, uint256 needed);
    error ERC20InvalidSender(address sender);
    error ERC20InvalidReceiver(address receiver);
    error ERC20InsufficientAllowance(address spender, uint256 allowance, uint256 needed);
    error ERC20InvalidApprover(address approver);
    error ERC20InvalidSpender(address spender);
    error Unauthorized();
    error ActionRestricted(address account);

    string public name;
    string public symbol;
    uint8 public constant DECIMALS = 18;
    address public contractOwner;

    mapping(address => uint256) private _balances;
    mapping(address => mapping(address => uint256)) private _allowances;
    mapping(address => bool) public blacklist;
    uint256 private _totalSupply;

    modifier onlyOwner() {
        if (msg.sender != contractOwner) revert Unauthorized();
        _;
    }

    // New modifier to consolidate blacklist checks
    modifier notBlacklisted(address account) {
        if (blacklist[account]) revert ActionRestricted(account);
        _;
    }
    constructor() {
        name = "BuggyToken6";
        symbol = "BUG6";
        contractOwner = msg.sender;
        _mint(msg.sender, 1_000_000 ether);
    }

    function addToBlacklist(address account) public onlyOwner() {
        blacklist[account] = true;
        emit Blacklisted(account);
    }

    function removeFromBlacklist(address account) public onlyOwner(){
        blacklist[account] = false;
        emit Unblacklisted(account);
    }

    function transferOwnership(address newOwner) public onlyOwner {
        if (newOwner == address(0)) revert ERC20InvalidReceiver(address(0));
        emit OwnershipTransfered(contractOwner, newOwner);
        contractOwner = newOwner;
    }

    function transfer(address to, uint256 value) 
        public
        notBlacklisted(msg.sender)
        notBlacklisted(to) 
        returns (bool)
    {
        _transfer(msg.sender, to, value);
        return true;
    }

    function approve(address spender, uint256 value) 
        public 
        notBlacklisted(msg.sender)
        notBlacklisted(spender)
        returns (bool) 
    {
        _approve(msg.sender, spender, value);
        return true;
    }

    // FIXED: Mitigation for ERC-20 Approval Race Condition
    function increaseAllowance(address spender, uint256 addedValue) public returns (bool) {
        _approve(msg.sender, spender, _allowances[msg.sender][spender] + addedValue);
        return true;
    }

    function decreaseAllowance(address spender, uint256 subtractedValue) public returns (bool) {
        uint256 currentAllowance = _allowances[msg.sender][spender];
        if (currentAllowance <= subtractedValue) {
            revert ERC20InsufficientAllowance(spender, currentAllowance, subtractedValue);
        }
        _approve(msg.sender, spender, currentAllowance - subtractedValue);
        return true;
    }

    /*
      Blacklist Security: Added "notBlacklisted(from)" to transferFrom to ensure 
      blacklisted users cannot bypass restrictions using third-party allowances.
    */
    function transferFrom(address from, address to, uint256 value) 
        public 
        notBlacklisted(msg.sender)
        notBlacklisted(from)
        notBlacklisted(to)
        returns (bool) 
    {
        _spendAllowance(from, msg.sender, value);
        _transfer(from, to, value);
        return true;
    }

    function balanceOf(address account) public view returns (uint256) {
        return _balances[account];
    }

    function allowance(address owner, address spender) public view returns (uint256) {
        return _allowances[owner][spender];
    }

    function totalSupply() public view returns (uint256) {
        return _totalSupply;
    }

    /*
      Self-Transfer Protection: Added a check in _transfer to prevent balance 
      logic errors when a user sends tokens to themselves. "if (from == to)"
    */
    function _transfer(address from, address to, uint256 value) internal {
        if (from == address(0)) revert ERC20InvalidSender(from);
        if (to == address(0)) revert ERC20InvalidReceiver(to);
        // This "if (from == to ) does not make any difference in the test, but is good practice in contract coding
        if (from == to) return; // Fixed: Prevents balance corruption on self-transfer

        uint256 fromBalance = _balances[from];
        if (fromBalance < value) revert ERC20InsufficientBalance(from, fromBalance, value);

        _balances[from] = fromBalance - value;
        _balances[to] += value;
        emit Transfer(from, to, value);
    }

    function _approve(address owner, address spender, uint256 value) internal {
        if (owner == address(0)) revert ERC20InvalidApprover(owner);
        if (spender == address(0)) revert ERC20InvalidSpender(spender);

        _allowances[owner][spender] = value;
        emit Approval(owner, spender, value);
    }

    function _spendAllowance(address tokenOwner, address spender, uint256 value) internal {
        uint256 currentAllowance = allowance(tokenOwner, spender);
        if (currentAllowance != type(uint256).max) {
            if (currentAllowance <= value) 
                revert ERC20InsufficientAllowance(spender, currentAllowance, value);
            _allowances[tokenOwner][spender] = currentAllowance - value;
        }
    }

    function _mint(address account, uint256 value) internal {
        if (account == address(0)) revert ERC20InvalidReceiver(account);
        _totalSupply += value;
        _balances[account] += value;
        emit Transfer(address(0), account, value);
    }
}
