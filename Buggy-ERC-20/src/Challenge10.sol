// SPDX-License-Identifier: CC-BY-NC-SA-4.0

/// ██████╗ ██╗  ██╗ █████╗ ██╗     ██╗     ███████╗███╗   ██╗ ██████╗ ███████╗    
/// ██╔════╝██║  ██║██╔══██╗██║     ██║     ██╔════╝████╗  ██║██╔════╝ ██╔════╝    
/// ██║     ███████║███████║██║     ██║     █████╗  ██╔██╗ ██║██║  ███╗█████╗      
/// ██║     ██╔══██║██╔══██║██║     ██║     ██╔══╝  ██║╚██╗██║██║   ██║██╔══╝      
/// ╚██████╗██║  ██║██║  ██║███████╗███████╗███████╗██║ ╚████║╚██████╔╝███████╗    
/// ╚═════╝╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝╚══════╝╚══════╝╚═╝  ╚═══╝ ╚═════╝ ╚══════╝    
                                                                               
///  ██╗ ██████╗                                                                   
/// ███║██╔═████╗                                                                  
/// ╚██║██║██╔██║                                                                  
///  ██║████╔╝██║                                                                  
///  ██║╚██████╔╝                                                                  
///  ╚═╝ ╚═════╝                                                                   
                                                                               
pragma solidity ^0.8.28;

/**
 * @title Challenge10
 */
contract Challenge10 {

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);


    error ERC20InsufficientBalance(address sender, uint256 balance, uint256 needed);
    error ERC20InvalidSender(address sender);
    error ERC20InvalidReceiver(address receiver);
    error ERC20InsufficientAllowance(address spender, uint256 allowance, uint256 needed);
    error ERC20InvalidApprover(address approver);
    error ERC20InvalidSpender(address spender);
    error ERC20InvalidSelfTransferFromEqualsTo(address from, address to);
    error Unauthorized();

    mapping(address => uint256) private _balances;
    mapping(address => mapping(address => uint256)) private _allowances;
    uint256 private _totalSupply;

    string private _name;
    string private _symbol;
    address public contractOwner;
    uint8 private constant DECIMALS = 18;

    constructor() {
        _name = "BuggyToken10";
        _symbol = "BUG10";
        contractOwner = msg.sender;
        emit OwnershipTransferred(address(0), msg.sender);
        _mint(msg.sender, 1_000_000 ether);
    }

    modifier onlyOwner() {
        if (msg.sender != contractOwner) revert Unauthorized();
        _;
    }

    ///////////////////////
    /*   View Functions  */
    ///////////////////////

    function name() public view returns (string memory) {
        return _name;
    }

    function symbol() public view returns (string memory) {
        return _symbol;
    }

    function decimals() public pure returns (uint8) {
        return DECIMALS;
    }

    function totalSupply() public view returns (uint256) {
        return _totalSupply;
    }

    function balanceOf(address account) public view returns (uint256) {
        return _balances[account];
    }

    function allowance(address owner, address spender) public view returns (uint256) {
        return _allowances[owner][spender];
    }

    ///////////////////////
    /* Public Functions */
    ///////////////////////

    function transfer(address to, uint256 amount) public returns (bool) {
        _transfer(msg.sender, to, amount);
        return true;
    }

    function approve(address spender, uint256 amount) public returns (bool) {
        _approve(msg.sender, spender, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) public returns (bool) {
        _spendAllowance(from, msg.sender, amount);
        _transfer(from, to, amount);
        return true;
    }

    function increaseAllowance(address spender, uint256 addedValue) public returns (bool) {
        _approve(msg.sender, spender, _allowances[msg.sender][spender] + addedValue);
        return true;
    }

    function decreaseAllowance(address spender, uint256 subtractedValue) public returns (bool) {
        uint256 currentAllowance = _allowances[msg.sender][spender];
        if (currentAllowance < subtractedValue) {
            revert ERC20InsufficientAllowance(spender, currentAllowance, subtractedValue);
        }
        _approve(msg.sender, spender, currentAllowance - subtractedValue);
        return true;
    }

    function mint(address account, uint256 amount) public onlyOwner {
         if (account == address(0)) revert ERC20InvalidSender(address(0));
        _mint(account, amount);
    }

    function burn(address account, uint256 amount) public onlyOwner {
        if (account == address(0)) revert ERC20InvalidSender(address(0));
        _burn(account, amount);
    }

    function transferOwnership(address newOwner) public onlyOwner {
        if (newOwner == address(0)) revert ERC20InvalidReceiver(address(0));
        _transferOwnership(newOwner);
    }

// Audit:  Not sure.  why transfer ownershi to address zero?
    function renounceOwnership() public onlyOwner {
        _transferOwnership(address(0));
    }

    /////////////////////////
    /* INTERNAL CORE LOGIC */
    /////////////////////////

    function _transfer(address from, address to, uint256 amount) internal {
        if (from == address(0)) revert ERC20InvalidSender(from);
        if (to == address(0)) revert ERC20InvalidReceiver(to);

        // Fixed: Prevents balance corruption on self-transfer
        if (from == to)
           revert ERC20InvalidSelfTransferFromEqualsTo(from, to);

        uint256 fromBalance = _balances[from];
        if (fromBalance < amount) revert ERC20InsufficientBalance(from, fromBalance, amount);

        _balances[from] = fromBalance - amount;
        _balances[to] += amount;
        emit Transfer(from, to, amount);
    }

    function _mint(address account, uint256 amount) internal {
        if (account == address(0)) revert ERC20InvalidReceiver(account);
        _totalSupply += amount;
        _balances[account] += amount;
        emit Transfer(address(0), account, amount);
    }

    function _burn(address account, uint256 amount) internal {
        if (account == address(0)) revert ERC20InvalidSender(address(0));
        if (_balances[account] < amount) revert ERC20InsufficientBalance(account, _balances[account], amount);

        _balances[account] -= amount;
        _totalSupply -= amount;
        emit Transfer(account, address(0), amount);
    }

    function _approve(address owner, address spender, uint256 amount) internal {
        if (owner == address(0)) revert ERC20InvalidApprover(owner);
        if (spender == address(0)) revert ERC20InvalidSpender(spender);

        _allowances[owner][spender] = amount;
        emit Approval(owner, spender, amount);
    }

    function _spendAllowance(address tokenOwner, address spender, uint256 value) internal {
        uint256 currentAllowance = allowance(tokenOwner, spender);
        if (currentAllowance != type(uint256).max) {
            if (currentAllowance < value) 
                revert ERC20InsufficientAllowance(spender, currentAllowance, value);
            _allowances[tokenOwner][spender] = currentAllowance - value;
        }
    }

    function _transferOwnership(address newOwner) internal {
        emit OwnershipTransferred(contractOwner, newOwner);
        contractOwner = newOwner;

    }
}
