# Assignment: Unit Testing the SimpleWallet Contract Using Foundry

## Objective
The goal of this assignment is to learn how to write effective unit tests in Foundry by testing the most important features of the `SimpleWallet` contract. 

You are not required to test every function. Instead, focus on the core functionality that demonstrates:
* Ownership and access control
* Ether deposits and withdrawals
* Custom errors
* Emergency mode
* Transaction tracking

This assignment is designed to emphasize quality over quantity.

---

## Setup

### Create a Test File
Create the following file path in your project directory:
`test/SimpleWallet.t.sol`

### Import Required Libraries
You will need to import the core Forge testing library and your target contract:
```solidity
import {Test} from "forge-std/Test.sol";
import {SimpleWallet} from "../src/SimpleWallet.sol";
```

### Test Contract Skeleton
Use this base layout to initialize your state variables and environment configuration:
```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import {Test} from "forge-std/Test.sol";
import {SimpleWallet} from "../src/SimpleWallet.sol";

contract SimpleWalletTest is Test {
    SimpleWallet wallet;

    address owner;
    address alice;
    address bob;

    function setUp() public {
        owner = address(this);
        alice = makeAddr("alice");
        bob = makeAddr("bob");

        wallet = new SimpleWallet();
    }
}
```

---

## Core Tasks

### Task 1: Verify Contract Deployment (10 Marks)
* **Goal**: Verify that the deployer becomes the wallet owner.
* **What to Test**: After deployment, calling `wallet.walletOwner()` should return `owner`.
* **Expected Result**: The test passes if the owner is correctly assigned during initialization configuration.
* **Hint**: Use `assertEq(...)`

### Task 2: Test Depositing Ether into the Contract (15 Marks)
* **Goal**: Verify that users can deposit Ether into the platform ledger.
* **Steps**:
  1. Provide Alice with a baseline Ether balance.
  2. Alice calls `depositToContract(...)` passing a valid chronological start time.
  3. Send exactly `1 ether` along with the transaction payload.
* **What to Verify**:
  * Contract balance increased exactly as expected.
  * An entry was generated inside the internal transaction storage.
* **Expected Result**: `wallet.getContractBalanceInWei() == 1 ether` and `transactionHistory.length == 1`
* **Hints**: Use the `vm.deal(...)` and `vm.prank(...)` cheatcodes.

### Task 3: Test Owner-Only Access Control (20 Marks)
* **Goal**: Verify that non-owners cannot transfer funds out of the wallet.
* **Scenario**: Alice attempts to call `transferFromContract(...)` to move funds to an external account.
* **Expected Result**: The transaction reverts with the custom error signature: `Unauthorized()`
* **Hint**: Intercept the breakdown using `vm.expectRevert(...)`
* **Learning Outcome**: Understanding access control restrictions via modifiers.

### Task 4: Test Owner Fund Transfer (20 Marks)
* **Goal**: Verify that the contract owner can transfer stored Ether out of the contract environment.
* **Scenario**: 
  1. Alice deposits Ether into the wallet.
  2. The contract owner executes a transfer to shift a portion of that balance to Bob.
* **What to Verify**:
  * Bob successfully receives the native Ether.
  * The contract’s overall liquidity balance decreases proportionally.
  * The execution registers a new entry inside the global transaction ledger history.
* **Expected Result**: All balances accurately reflect the transfer parameters.

### Task 5: Test Emergency Mode (15 Marks)
* **Goal**: Verify that activating emergency mode successfully blocks standard operations.
* **Scenario**:
  1. The owner calls `toggleEmergencyMode()` to isolate the state.
  2. Alice attempts a standard function call like depositing Ether.
* **Expected Result**: The transaction reverts with the custom error signature: `EmergencyActive()`
* **Learning Outcome**: Understanding pause/emergency-stop design patterns.

### Task 6: Test Emergency Withdrawal (10 Marks)
* **Goal**: Verify that the owner can clear out all stored funds while emergency status is active.
* **Scenario**:
  1. Accumulate a baseline Ether balance inside the wallet contract.
  2. Toggle the emergency status switch to active.
  3. Call `emergencyWithdrawal()`.
* **What to Verify**:
  * The contract balance immediately drops to zero.
  * The owner's structural address balance increases by the exact total amount pulled.
* **Hint**: Store balances as localized snapshots before and after execution to perform robust math checks.

### Task 7: Verify Transaction Recording (10 Marks)
* **Goal**: Verify that transactions are correctly stored inside the struct sequence.
* **Scenario**: Perform two consecutive actions back-to-back:
  1. A user deposits Ether.
  2. The owner transfers Ether out to a separate user.
* **What to Verify**: Call `getTransactionHistory()` and explicitly parse the elements inside the array to validate:
  * Total structural history length.
  * Recorded `sender` address.
  * Recorded `receiver` address.
  * Value tracking accurate to the exact `amount` in wei.
* **Learning Outcome**: Reading, structuring, and validating nested struct data arrays returned from smart contracts.

---

## Bonus Challenge (Optional)

### Suspicious User Detection
The contract increases a user's suspicious activity tally anytime a transaction hits the fallback function sequence.

* **Challenge**: Create a helper contract inside your test suite file that repeatedly sends unformatted or raw transactions to trigger the wallet's `fallback()` or `receive()` handler functions. Once the target account's tracking tally hits exactly `5` marks, attempt a standard action like `depositToContract(...)`.
* **Expected Result**: The final execution block triggers a revert containing the custom error: `SuspiciousActivityDetected()`
* **Hint**: Because the target validation looks at the transaction sender, your tracking targets the deployment instance address of your helper attacker contract.

---

## Submission Requirements
1. **Test File**: Submit your completed implementation code inside `test/SimpleWallet.t.sol`.
2. **Test Output**: Execute the test commands inside your workspace shell terminal:
   ```bash
   forge test -vv
   ```
   Include a complete log screenshot demonstrating that all test cases execute successfully without compilation issues.

---

## Grading Rubric (100 Marks Total)

| Task | Marks Allocated |
| :--- | :--- |
| Deployment Test | 10 |
| Deposit Test | 15 |
| Owner Access Control Test | 20 |
| Owner Transfer Test | 20 |
| Emergency Mode Test | 15 |
| Emergency Withdrawal Test | 10 |
| Transaction Recording Test | 10 |
| **Total Available** | **100 Marks** |

---

## Expected Foundry Concepts Used
Students must demonstrate mastery over the following primary internal verification tools:
* `vm.prank()`
* `vm.deal()`
* `vm.expectRevert()`
* `assertEq()`
* `assertTrue()`

These represent the fundamental primitives of execution modeling required before advancing onto complex enterprise workflows like fuzzing or state invariant testing.


## Url: https://docs.google.com/document/d/1YOy8-JH3LPm_dJTimy_Nw3JmnlhInJuHKlds6Kh6zcM/edit?tab=t.0#heading=h.py1393yp5his