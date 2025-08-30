// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol";
import "../src/cfunding.sol";

contract DeployCrwodFunding is Script {
    function run() external {
        vm.startBroadcast();

        new crowdfunding(1 ether, 0.5 ether, 1 days);

        vm.stopBroadcast();
    }
}
