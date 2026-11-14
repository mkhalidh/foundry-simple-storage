// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Test, console} from "forge-std/Test.sol";
import {SimpleStorage} from "../src/SimpleStorage.sol";

// ---------------------------------------------------------------------------
// UNIT TESTS
// These run in Foundry's own local EVM (a fresh, in-memory blockchain).
// They do NOT touch Sepolia. They are fast and prove the CONTRACT LOGIC works.
// ---------------------------------------------------------------------------
contract SimpleStorageTest is Test {
    SimpleStorage public simpleStorage;

    // setUp() runs before EVERY test function, giving each test a fresh contract.
    function setUp() public {
        simpleStorage = new SimpleStorage();
    }

    // The contract deploys successfully and starts at 0 (default uint256 value).
    function test_StartsAtZero() public view {
        assertEq(simpleStorage.retrieve(), 0);
    }

    // A number can be stored and then retrieved.
    function test_StoreAndRetrieve() public {
        simpleStorage.store(42);
        assertEq(simpleStorage.retrieve(), 42);
    }

    // Updating the number overwrites the old value.
    function test_UpdateNumber() public {
        simpleStorage.store(42);
        simpleStorage.store(99);
        assertEq(simpleStorage.retrieve(), 99);
    }

    // The mapping / addPerson feature works too.
    function test_AddPerson() public {
        simpleStorage.addPerson("Alice", 7);
        assertEq(simpleStorage.nameToFavoriteNumber("Alice"), 7);
    }
}

// ---------------------------------------------------------------------------
// SEPOLIA INTEGRATION (FORK) TEST
// This one DOES talk to Sepolia: it copies Sepolia's current state locally and
// runs against it. It proves your SEPOLIA_RPC_URL actually reaches the network.
// It still simulates locally — it does NOT broadcast a real transaction.
// It skips automatically if SEPOLIA_RPC_URL is not set, so normal `forge test`
// never breaks when you have not configured an RPC yet.
// ---------------------------------------------------------------------------
contract SepoliaForkTest is Test {
    function test_SepoliaRpcIsReachable() public {
        string memory rpc = vm.envOr("SEPOLIA_RPC_URL", string(""));
        if (bytes(rpc).length == 0) {
            console.log("SEPOLIA_RPC_URL not set -> skipping Sepolia fork test.");
            return;
        }

        // vm.createSelectFork(): pull live Sepolia state over the RPC and use it.
        vm.createSelectFork(rpc);

        // If the fork connected to the real Sepolia, the chain id must be 11155111.
        assertEq(block.chainid, 11155111);
    }
}
