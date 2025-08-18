//SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test} from "forge-std/Test.sol";
import {Raffle} from "../../src/Raffle.sol";
import "../../script/DeployRaffle.s.sol";
import {VRFCoordinatorV2_5Mock} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";
import {HelperConfig} from "../../script/HelperConfig.s.sol";
import "../../script/Interactions.s.sol";

contract Interactions is Test {
    // This contract is used to run integration tests
    // It can be used to interact with the Raffle contract
    // and test its functionality in a real environment.
    Raffle public raffle;
    HelperConfig public helperConfig;

    uint256 entranceFee;
    uint256 interval;
    address vrfCoordinator;
    bytes32 gasLane;
    uint256 subscriptionId;
    uint32 callbackGasLimit;

    address public PLAYER = makeAddr("player");
    uint256 public constant STARTING_PLAYER_BALANCE = 10 ether;

    /** Events */
    event RaffleEntered(address indexed player);
    event WinnerPicked(address indexed winner);

    function setUp() public {
        DeployRaffle deployRaffle = new DeployRaffle();
        (raffle, helperConfig) = deployRaffle.run();
    }

    function testUserCanCreateSubscriptionUsingConfig() public {
        HelperConfig config = new HelperConfig();
        address coordinator = config.getConfig().vrfCoordinator;

        // simulate subscription creation
        uint256 subId = VRFCoordinatorV2_5Mock(coordinator)
            .createSubscription();

        // assert subscription exists
        (
            uint96 balance,
            uint96 nativeBalance,
            uint64 reqCount,
            address subOwner,
            address[] memory consumers
        ) = VRFCoordinatorV2_5Mock(coordinator).getSubscription(subId);

        assertEq(balance, 0, "new sub should start with 0 LINK");
        assertEq(reqCount, 0, "new sub should have no requests yet");
    }

    function testUserCanCreateSubscription() public {
        // Create a new CreateSubscription contract instance
        CreateSubscription createSubscription = new CreateSubscription();

        // Call the function to create subscription using config
        (uint256 subId, address coordinator) = createSubscription
            .createSubscriptionUsingConfig();

        // Assert the subscription was created successfully
        assertGt(subId, 0, "Subscription ID should be greater than 0");

        // Verify subscription exists and has correct initial values
        (
            uint96 balance,
            uint96 nativeBalance,
            uint64 reqCount,
            address subOwner,
            address[] memory consumers
        ) = VRFCoordinatorV2_5Mock(coordinator).getSubscription(subId);

        assertEq(balance, 0, "new sub should start with 0 LINK");
        assertEq(
            nativeBalance,
            0,
            "new sub should start with 0 native balance"
        );
        assertEq(reqCount, 0, "new sub should have no requests yet");
        assertNotEq(
            subOwner,
            address(0),
            "subscription should have a valid owner"
        );
        assertEq(
            consumers.length,
            0,
            "new sub should have no consumers initially"
        );
    }
}
