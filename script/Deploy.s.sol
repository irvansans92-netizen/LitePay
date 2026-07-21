// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script, console} from "forge-std/Script.sol";
import {PaymentLink} from "../src/PaymentLink.sol";

contract DeployScript is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerPrivateKey);

        PaymentLink link = new PaymentLink();
        console.log("PaymentLink deployed at:", address(link));

        vm.stopBroadcast();
    }
}
