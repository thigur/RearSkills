// SPDX-License-Identifier: CC-BY-NC-SA-4.0
pragma solidity >=0.8.28;

/// ██████╗ ██╗  ██╗ █████╗ ██╗     ██╗     ███████╗███╗   ██╗ ██████╗ ███████╗
/// ██╔════╝██║  ██║██╔══██╗██║     ██║     ██╔════╝████╗  ██║██╔════╝ ██╔════╝
/// ██║     ███████║███████║██║     ██║     █████╗  ██╔██╗ ██║██║  ███╗█████╗
/// ██║     ██╔══██║██╔══██║██║     ██║     ██╔══╝  ██║╚██╗██║██║   ██║██╔══╝
/// ╚██████╗██║  ██║██║  ██║███████╗███████╗███████╗██║ ╚████║╚██████╔╝███████╗
/// ╚═════╝╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝╚══════╝╚══════╝╚═╝  ╚═══╝ ╚═════╝ ╚══════╝
///
///  ██████╗ ██████╗
/// ██╔═████╗╚════██╗
/// ██║██╔██║ █████╔╝
/// ████╔╝██║██╔═══╝
/// ╚██████╔╝███████╗
/// ╚═════╝ ╚══════╝

/// @notice Modern and gas efficient ERC20
contract Challenge02 {
    event Transfer(address indexed from, address indexed to, uint256 amount);
    event Approval(address indexed owner, address indexed spender, uint256 amount);

    string public name;
    string public symbol;
    uint8 public immutable decimals;
    uint256 public totalSupply;

    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    constructor(
        string memory _name, 
        string memory _symbol, 
        uint8 _decimals,
        uint256 _initialSupply
    ) {
        name = _name;
        symbol = _symbol;
        decimals = _decimals;
        _mint(msg.sender, _initialSupply);
    }

    /*
        Audit:

        The approve(address owner, address spender, uint256 amount) function should 
        only require the spender and amount as parameters, and set the allowance 
        for the caller (msg.sender) as the owner. The current implementation allows anyone
         to set the allowance for any arbitrary owner, which is a major access control flaw.

         Vulnerability: Anyone can call approve(anyVictim, attacker, 1,000,000) to give 
         themselves an allowance for any account without permission.

         This function does not follow the standard ERC20 interface which accepts only 
         address spender, uint256 amount.

        * @dev FIXED: Removed the 'owner' parameter. 
        * Users can only approve spenders for their own msg.sender balance.
    */
    function approve(address spender, uint256 value) public returns (bool success) {
        require(spender != address(0), "Approve to zero address");
        allowance[msg.sender][spender] = value;
        emit Approval(msg.sender, spender, value);   //MUST trigger on any successful call to approve(address _spender, uint256 _value).
        return true;
    }

    /*
        The transfer function has 'balanceOf[msg.sender] -= amount;', which is vulnerable 
        to an underflow if a user tries to transfer more tokens than they own. 
        This will revert the transaction in modern Solidity (version 0.8.0+), 
        but a malicious user can intentionally trigger this to cause a denial-of-service 
        condition or unexpected behavior. The subsequent use of 
        'unchecked { balanceOf[to] += amount; }' does not address the initial subtraction error.

         * @dev FIXED: Removed 'unchecked' from addition to prevent overflows.
        * Solidity 0.8+ handles underflow/overflow automatically.
    */
    function transfer(address to, uint256 amount) public virtual returns (bool success) {
        require(to != address(0), "Transfer to zero address");
        require(balanceOf[msg.sender] >= amount, "Insufficient balance");

        balanceOf[msg.sender] -= amount;
        balanceOf[to] += amount;
        emit Transfer(msg.sender, to, amount);
        return true;
    }

    /* 
        Audit: 

        The transferFrom function incorrectly subtracts from the allowance before c
        hecking if the sender has sufficient balance, and the subtraction logic 
        'allowed - amount' might underflow if the allowance is less than the 
        requested amount'
        The conditional check for 'type(uint256).max' for "infinite" approval works, 
        but the overall implementation has race conditions and potential for 
        front-running attacks (known as the "ERC20 Approval Race Condition") if 
        not handled carefully, though this specific implementation avoids the 
        common race condition by not requiring a "zero then set" pattern.

        * @dev FIXED: Properly updates allowance and validates recipient.
    */
    function transferFrom(address from, address to, uint256 amount) public virtual returns (bool success) {
        require( to != address(0), "Transfer to zero address");
        uint256 currentAllowance = allowance[from][msg.sender];

        if (currentAllowance != type(uint256).max) {
            require(currentAllowance >= amount, "Insufficient allowance");
            unchecked {
                allowance[from][msg.sender] = currentAllowance - amount;                
            }
        }

        require(balanceOf[from] >= amount, "Insufficient balance");
        balanceOf[from] -= amount;
        balanceOf[to] += amount;

        emit Transfer(from, to, amount);
        return true;
    }

    /* 
        Audit: One Fix 
        _mint, performs subtractions and additions without sufficient validation, 
        leading to potential underflow or overflow issues in specific scenarios.
    */

    function _mint(address to, uint256 amount) internal virtual {
        require( to != address(0), "ERC20: mint to the zero address");
        totalSupply += amount;
        balanceOf[to] += amount;
        emit Transfer(address(0), to, amount);
    }

    /* 
        Audit: One Fix 
        _burn, performs subtractions and additions without sufficient validation, 
        leading to potential underflow or overflow issues in specific scenarios.
    */
    // function _burn(address from, uint256 amount) internal virtual {
    //     require(from != address(0), "ERC20: burn fromthe zero address");          // Fix:  require from not equal to address zero
    //     require(balanceOf[from] >= amount, "Burn amount exceeds balance");    // Fix: require amount to be burned <= balanceOf[from]
    //     balanceOf[from] -= amount;
    //     totalSupply -= amount;

    //     emit Transfer(from, address(0), amount);
    // }
}
