// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.13;

contract IsPrime {
    /**
     * The goal of this exercise is to return if "number" is prime or not (true or false)
     */
    function isPrime(uint256 number) public view returns (bool) {
        //Numbers less than 2 are not prime
        if (number < 2) {
            return false;
        }
        //2 is the only even prime number
        if (number == 2) {
            return true;
        }
        //Check for divisibility from 2 to the square root of the number
        for (uint256 i = 2; i * i <= number; i++) {
            if (number % i == 0) {
                return false;   //If divisible by any number, its not prime
            }
        }
        return true;  //If no divisors were found, it is prime
    }
}
