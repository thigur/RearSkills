pragma solidity 0.8.28;

interface IERC20 {
    function name() external view returns (string memory);
}


contract TryCatchSimple {

    function main(IERC20 tokenAddress) public view returns (string memory) {
        // use try catch to return the name of the token using .name()
        // if the call fails, return an empty string

        // Cast the address to the interface type to make an external call
        IERC20 token = IERC20(tokenAddress);

        try token.name() returns (string memory name) {
            // This block executes if the call to name() is successful
            return name;
        } catch {
            // This block executes if the call to name() fails (e.g., reverts, runs out of gas, or method doesn't exist)
            return "";
        }
   }
}
