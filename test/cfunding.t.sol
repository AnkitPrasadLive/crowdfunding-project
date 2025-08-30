// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "forge-std/Test.sol";
import "../src/cfunding.sol";

contract crowdfundingTest is Test {
    crowdfunding cf;
    address owner = address(this);
    address alice = address(0x1);
    address bob = address(0x2);

    function setUp() public {
        cf = new crowdfunding(1 ether, 0.5 ether, 1 days);
    }

    function testFundAndTrack() public {
        vm.deal(alice, 1 ether);
        vm.prank(alice);
        cf.fund{value: 0.5 ether}();

        assertEq(cf.contributions(alice), 0.5 ether);
        assertEq(cf.totalFunds(), 0.5 ether);
    }

    function testFundZeroRevert() public {
        vm.expectRevert(crowdfunding.ZeroContribution.selector);
        cf.fund{value: 0}();
    }

    function testMaxContributionLimit() public {
        vm.deal(bob, 1 ether);
        vm.prank(bob);
        cf.fund{value: 0.5 ether}();

        vm.expectRevert(crowdfunding.ExceedsMax.selector);
        vm.prank(bob);
        cf.fund{value: 0.1 ether}();
    }

    function testWithdrawBeforeGoalRevert() public {
        vm.deal(alice, 0.5 ether);
        vm.prank(alice);
        cf.fund{value: 0.5 ether}();

        vm.expectRevert(crowdfunding.GoalNotReached.selector);
        cf.withdrawFunds();
    }
}
