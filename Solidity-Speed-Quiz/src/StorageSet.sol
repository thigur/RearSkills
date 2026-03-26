// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity 0.8.28;

library StorageSetLib {

    // Defines a new data type S containing a single uint256 value x.
    struct S {
        uint256 x;
    }

    // implement the function increment(...) that increments the value of x in the struct S
    // Function must take storage reference, marked internal to be linked

    /*
      function increment(S storage self)
      Takes 'S storage self' as an argument. This means it accepts a 
      reference (pointer) to an instance of S that lives in the blockchain storage.

      The storage keyword is crucial. It tells the function to point directly 
      to the data sitting in the contract’s permanent storage, rather than 
      creating a temporary copy in memory.

      Modifies self.x, which directly updates the original 
      struct stored in the calling contract.

      Because it is 'internal', the compiler merges this library code directly into 
      the calling contract (StorageSet), making it faster and not 
      requiring a separate library deployment.
    */
    function increment(S storage self) internal {
        self.x += 1;
    }
}


contract StorageSet {
    /*
      StorageSetLib.S public s;: Declares a state variable s 
      of type S defined in the library.
    */
    StorageSetLib.S public s;

    // Attach library functions to struct S
    /*
      using StorageSetLib for StorageSetLib.S;: 
      This is the key directive. It attaches all library functions from StorageSetLib 
      (that accept S storage as their first argument) to the StorageSetLib.S data type.

      This is the "magic" line. It tells Solidity to attach all functions from 
      the library to the struct S. This is why you can call s.increment() instead 
      of StorageSetLib.increment(s).
    */
    using StorageSetLib for StorageSetLib.S;

    function main() public {
        /*
          When this (s.increment) is called in the main function, it updates 
          the state variable x permanently on the blockchain.
        */
         s.increment();
    }
}