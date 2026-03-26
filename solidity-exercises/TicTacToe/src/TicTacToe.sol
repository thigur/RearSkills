// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.13;

contract TicTacToe {
    /* 
        This exercise assumes you know how to manipulate nested array.
        1. This contract checks if TicTacToe board is winning or not.
        2. Write your code in `isWinning` function that returns true if a board is winning
           or false if not.
        3. Board contains 1's and 0's elements and it is also a 3x3 nested array.
    */
   // uint8[3][3] public board;

    function isWinning(uint8[3][3] memory board) public pure returns (bool) {

        // uint8[8][3] memory winningCombinations = [
        //     [0, 1, 2], // Top row
        //     [3, 4, 5], // Middle row
        //     [6, 7, 8], // Bottom row
        //     [0, 3, 6], // Left column
        //     [1, 4, 7], // Middle column
        //     [2, 5, 8], // Right column
        //     [0, 4, 8], // Main diagonal
        //     [6, 4, 2]  // Anti-diagonal
        // ];

        // Check rows and columns
        for (uint8 i = 0; i < 3; i++) {
            // Check row: [i][0], [i][1], [i][2]
            if (board[i][0] != 0 && board[i][0] == board[i][1] && board[i][1] == board[i][2]) {
                return true;
            }
            // Check column: [0][i], [1][i], [2][i]
            if (board[0][i] != 0 && board[0][i] == board[1][i] && board[1][i] == board[2][i]) {
                return true;
            }
        }

        // Check diagonals
        // Check main diagonal: [0][0], [1][1], [2][2]
        if (board[0][0] != 0 && board[0][0] == board[1][1] && board[1][1] == board[2][2]) {
            return true;
        }

        // Check anti-diagonal: [0][2], [1][1], [2][0]
        if (board[0][2] != 0 && board[0][2] == board[1][1] && board[1][1] == board[2][0]) {
            return true;
        }

        // If no winning condition is met
        return false;
    }
}
