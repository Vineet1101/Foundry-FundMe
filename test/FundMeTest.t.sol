//SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Test,console} from "forge-std/Test.sol";
import {FundMe} from "../src/FundMe.sol";
import {DeployFundMe} from "../script/DeployFundMe.s.sol";

contract FundMeTest is Test{
    FundMe fundMe;
    DeployFundMe deployFundMe;
    address SENDER=makeAddr("SENDER");

    function setUp() public{
        // fundMe=new FundMe();
        deployFundMe=new DeployFundMe();
        fundMe=deployFundMe.run();
    }
    modifier funded() {
        vm.deal(SENDER,1 ether);
        vm.prank(SENDER);
        fundMe.fund{value:0.1 ether}();
        _;
    }

    function testPriceFeedVersionIsAccurate() public view{
        uint256 ans=fundMe.getVersion();
        console.log(ans);
        assertEq(ans,4);
    }

    function testFundFailsWithoutEnoughETH() public{
        vm.expectRevert();
        fundMe.fund{value:0.0000000001 ether}();
    }

    function testFundUpdatesFundedDataStructure() public funded{
        assertEq(fundMe.getAddressToAmountFunded(SENDER),100000000000000000);
    }

    function testFunderIsUpdated() public funded{
        assertEq(fundMe.getFunder(0),SENDER);
    }

    function testOnlyOwnerCanWithdraw()public funded{
        vm.expectRevert();
        fundMe.expensiveWithdraw();
    }

    function testOwnerBalanceUpdatesAfterWithdraw() public funded {
        uint256 startingOwnerBalance=fundMe.getOwner().balance;
        uint256 startingFundMeBalance=address(fundMe).balance;

        vm.prank(fundMe.getOwner());
        fundMe.expensiveWithdraw();

        uint256 endingOwnerBalance=fundMe.getOwner().balance;
        uint256 endingFundMeBalance=address(fundMe).balance;

        assertEq(endingFundMeBalance,0);
        assertEq(startingFundMeBalance+startingOwnerBalance,endingOwnerBalance);
    }

    function testExpensiveWithdrawWithMultipleFunders() public funded{
        address sender;
        for(uint256 i=1;i<10;i++){
            sender=address(uint160(i));
            vm.deal(sender,1 ether);
            vm.prank(sender);
            fundMe.fund{value:0.1 ether}();
        }
    
        uint256 startingOwnerBalance=fundMe.getOwner().balance;
        uint256 startingFundMeBalance=address(fundMe).balance;

        vm.prank(fundMe.getOwner());
        fundMe.cheaperWithdraw();

        uint256 endingOwnerBalance=fundMe.getOwner().balance;
        uint256 endingFundMeBalance=address(fundMe).balance;

        assertEq(endingFundMeBalance,0);
        assertEq(startingFundMeBalance+startingOwnerBalance,endingOwnerBalance);
    
    
    }


    function testCheaperWithdrawWithMultipleFunders() public funded{
        address sender;
        for(uint256 i=1;i<10;i++){
            sender=address(uint160(i));
            vm.deal(sender,1 ether);
            vm.prank(sender);
            fundMe.fund{value:0.1 ether}();
        }

        uint256 startingOwnerBalance=fundMe.getOwner().balance;
        uint256 startingFundMeBalance=address(fundMe).balance;

        vm.prank(fundMe.getOwner());
        fundMe.cheaperWithdraw();

        uint256 endingOwnerBalance=fundMe.getOwner().balance;
        uint256 endingFundMeBalance=address(fundMe).balance;

        assertEq(endingFundMeBalance,0);
        assertEq(startingFundMeBalance+startingOwnerBalance,endingOwnerBalance);

    }

}