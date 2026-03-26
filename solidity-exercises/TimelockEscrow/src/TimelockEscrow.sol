// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.13;

contract TimelockEscrow {

    /**
     * The goal of this exercise is to create a Time lock escrow.
     * A buyer deposits ether into a contract, and the seller cannot withdraw it until 
     * 3 days passes. Before that, the buyer can take it back
     * Assume the owner is the seller
     */

    address public seller;
    address public buyer;
    uint256 public lockTime;
    uint256 public constant DURATION = 3 days;
    mapping(address => uint256) public balances;

    enum State {Created, Locked, Released, Refunded}
    State public currentState;

    event FundsDeposited(uint256 amount);
    event Withdrawn(uint256 amount);
    event Refunded(uint256 amount);

    constructor(address _seller) {
        seller = _seller;   // owner is the seller
        // `buyer` will be set when the first order is created
        currentState = State.Created;
    }
    
    /**
     * creates a buy order between msg.sender and seller
     * escrows msg.value for 3 days which buyer can withdraw at anytime before
      * 3 days but afterwhich only seller can withdraw should revert if
     *  an active escrow still exist or last escrow hasn't been withdrawn
     */
    function createBuyOrder() external payable {
        require(currentState == State.Created, "An active escrow already exists");
        require(msg.value > 0, "Amount must be > 0");

        // record the buyer and amount
        buyer = msg.sender;
        balances[buyer] = msg.value;

        lockTime = block.timestamp + DURATION;
        currentState = State.Locked;

        emit FundsDeposited(msg.value);
    }

    /**
     * allows seller to withdraw after 3 days of the escrow with the provided buyer
     */
    function sellerWithdraw(address _buyer) external {
        require(msg.sender == seller, "Only seller can withdraw after 3 days");
        require(currentState == State.Locked, "Funds not locked");
        require(block.timestamp >= lockTime, "Too early to withdraw");

        currentState = State.Released;
        uint256 amount = balances[_buyer];
        // clear balance to avoid re‑use
        balances[_buyer] = 0;

        (bool success, ) = seller.call{value: amount}("");
        require(success, "Transfer failed");

        emit Withdrawn(amount);
    }


    /**
     * allows buyer to withdraw at anytime before the end of the escrow (3 days)
     */
    function buyerWithdraw() external {
        require(msg.sender == buyer, "only buyer can call this function");
        require(currentState == State.Locked, "Nothing to reclaim");
        require(block.timestamp < lockTime, "Too late already locked 3 days later");

        currentState = State.Refunded;
        uint256 amount = balances[buyer];
        balances[buyer] = 0;

        (bool success, ) = buyer.call{value: amount}("");
        require(success, "Refund failed");

        emit Refunded(amount);
    }

    // Getter returns the escrowed amount of `buyer`
    function buyerDeposit(address _buyer) external view returns (uint256) {
        return balances[_buyer];
    }

    receive() external payable {
        emit FundsDeposited(msg.value);
    }
}
