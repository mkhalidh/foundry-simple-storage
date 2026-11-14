// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

// forge-std/Script.sol gives us the `Script` base contract and the `vm` cheatcodes
// (special helper functions that only exist inside Foundry, not on a real blockchain).
import {Script} from "forge-std/Script.sol";
import {SimpleStorage} from "../src/SimpleStorage.sol";

contract DeploySimpleStorage is Script {
    // `run()` is the entry point Foundry calls when you execute this script.
    // It returns the deployed contract so tests/other scripts can reuse it.
    function run() external returns (SimpleStorage) {
        // vm.envUint(): read an environment variable and parse it as a uint256.
        // We store the private key as a number so Foundry can use it to sign.
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");

        // vm.startBroadcast(): everything between start and stop is turned into
        // REAL transactions, signed with `deployerKey`, and sent to the network.
        vm.startBroadcast(deployerKey);

        // This line is the actual deployment transaction.
        SimpleStorage simpleStorage = new SimpleStorage();

        // vm.stopBroadcast(): stop recording transactions to broadcast.
        vm.stopBroadcast();

        return simpleStorage;
    }
}
