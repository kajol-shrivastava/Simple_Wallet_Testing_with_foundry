// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {SimpleWallet} from "../src/SimpleWallet.sol";

contract ContractAttacker {
    SimpleWallet immutable wallet;

    constructor(address _walletTarget) {
        wallet = SimpleWallet(payable(_walletTarget));
    }

    // Sends raw native value to the wallet 5 separate times
    function provokeSuspiciousCounter() external payable {
        for (uint256 i = 0; i < 7; i++) {
            // Sending plain value (1 wei) with zero data ("") hits your fallback/receive
            (bool success, ) = address(wallet).call{value: 1}("test");
            require(success, "Raw value transfer failed");
        }
    }

    // Attempts to call the standard deposit function after getting flagged
    function attemptDeposit(uint256 startTimeParam) external payable {
        wallet.depositToContract{value: msg.value}(startTimeParam);
    }

    // Needed to receive any funds or handle setup transfers
    receive() external payable {}
}



contract CounterTest is Test {
      SimpleWallet wallet;

        address owner;
        address alice;
        address bob;
        // Add this inside CounterTest so it can accept the emergency withdrawal funds
        receive() external payable {}

        function setUp() public {
            owner = address(this); // address(this) : address of our test contract
            alice = makeAddr("alice");
            bob = makeAddr("bob");

            wallet = new SimpleWallet();
        }


    //Test 1 
    function test_ownership_after_deployment() public {
        
        assertEq(wallet.walletOwner(), owner);
    }

    function test_contract_bal_after_deposit() public {

        //Use vm.warp to set the blockchain time to a future date, and pass a startTime that is older than that date.
        // 1. Advance the block timestamp to 1000
        vm.warp(1000);

        vm.prank(alice);
        vm.deal(alice , 1 ether);

        uint256 starttime = 500; //lower that 
        wallet.depositToContract{value : 1 ether}(starttime);
        
        assertEq(wallet.getContractBalanceInWei(), 1 ether);
        assertEq(wallet.getTransactionHistory().length, 1 );

    }

    // //Test 3
    function test_owner_only_access() public {

        vm.prank(alice);


        vm.expectRevert(
            abi.encodeWithSelector(
                SimpleWallet.Unauthorized.selector
            )
        );   

        address receiver = bob;


        // Explicitly cast bob to a payable address here: Solidity will not automatically make it payable since solidity 8

         wallet.transferFromContract(payable(receiver) , 1 ether);
     
        
    }

    function test_owner_fund_transfer() public {
        vm.warp(1000); //for future time

        vm.prank(alice);
        vm.deal(alice , 10 ether);

        uint256 starttime = 500;
        wallet.depositToContract{value: 2 ether}(starttime);

        vm.prank(owner);
        wallet.transferFromContract(payable(bob) , 1 ether);


        
        assertEq(bob.balance, 1 ether);
        assertEq(wallet.getContractBalanceInWei(), 1 ether);
    }

    function test_emergency_mode() public {
        vm.warp(1000);
        vm.prank(owner);
        wallet.toggleEmergencyMode();

        vm.prank(alice);
        vm.deal(alice, 10 ether);



        vm.expectRevert(SimpleWallet.EmergencyActive.selector);

        wallet.depositToContract{value: 1 ether}(500);
        
    }

    function test_emergency_withdrawal() public {
        //setting owner bal to 0
        vm.deal(owner, 0);

        vm.warp(1000);
        vm.prank(alice);
        vm.deal(alice, 10 ether);

        wallet.depositToContract{value: 1 ether}(500);
        assertEq(wallet.getContractBalanceInWei() , 1 ether);

        vm.prank(owner);
        wallet.toggleEmergencyMode();

        vm.prank(owner);
        wallet.emergencyWithdrawal();

        assertEq( wallet.getOwnerBalanceInWei() , 1 ether );
        assertEq(wallet.getContractBalanceInWei() , 0 ether);
        
    }

    function test_transaction_history() public {
        uint256 expectedTime = 1000;
        vm.warp(expectedTime);

        vm.prank(alice);
        vm.deal(alice , 2 ether);
        uint256 starttime = 500 ;

       //First Transaction
        wallet.depositToContract{value: 1 ether}(starttime);

        //Second Transaction
        vm.prank(owner);
        wallet.transferFromContract(payable(bob) , 1 ether);

        SimpleWallet.Transaction[] memory history = wallet.getTransactionHistory();

        assertEq(history.length, 2);

        SimpleWallet.Transaction memory firstTx = history[0];
        SimpleWallet.Transaction memory secondTx = history[1];
     
        // Verify data for firstTc
            assertEq(firstTx.sender, alice, "Incorrect sender recorded");
            assertEq(firstTx.receiver, address(wallet), "Incorrect receiver recorded");
            assertEq(firstTx.timestamp, expectedTime, "Incorrect timestamp recorded");
            assertEq(firstTx.amount, 1 ether, "Incorrect amount recorded");


          // Verify data for secondTx
            assertEq(secondTx.sender, address(wallet), "Incorrect sender recorded");
            assertEq(secondTx.receiver, bob, "Incorrect receiver recorded");
            assertEq(secondTx.timestamp, expectedTime, "Incorrect timestamp recorded");
            assertEq(secondTx.amount, 1 ether, "Incorrect amount recorded");

        
    }

    function test_revert_on_fifth_suspicious_activity() public {
        vm.warp(1000);
        ContractAttacker attacker = new ContractAttacker(address(wallet));
        vm.deal(address(attacker), 10 ether);

        // 1. Send plain Ether 5 times to hit the fallback() function explicitly
        attacker.provokeSuspiciousCounter();

        // 2. Expect the 6th call (the legitimate deposit attempt) to fail
        vm.expectRevert(
            abi.encodeWithSelector(SimpleWallet.SuspiciousActivityDetected.selector)
        );

        // 3. This call goes to an actual function but gets blocked by the modifier
        attacker.attemptDeposit{value: 1 ether}(500);
  }

}
