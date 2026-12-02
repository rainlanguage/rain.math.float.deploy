// SPDX-License-Identifier: LicenseRef-DCL-1.0
// SPDX-FileCopyrightText: Copyright (c) 2020 Rain Open Source Software Ltd
pragma solidity =0.8.25;

import {Test} from "forge-std-1.17.0/src/Test.sol";
import {DeploySuite} from "src/abstract/RainDeploySuitesBase.sol";
import {DecimalFloatDeploySuites} from "src/abstract/DecimalFloatDeploySuites.sol";
import {LibReleasedSuites} from "src/lib/LibReleasedSuites.sol";
import {UnreleasableVersion} from "rain-deploy-0.1.46/src/lib/LibRainDeploySnapshot.sol";

contract DecimalFloatDeploySuitesZerogTest is DecimalFloatDeploySuites, Test {
    function externalReleasedBeforeZerog(string memory suite) external pure returns (bool) {
        return releasedBeforeZerog(suite);
    }

    function assertPreZerogRoster(string[] memory networks) internal pure {
        assertEq(networks.length, 9);
        assertEq(networks[0], "arbitrum");
        assertEq(networks[1], "base");
        assertEq(networks[2], "base_sepolia");
        assertEq(networks[3], "bsc");
        assertEq(networks[4], "ethereum");
        assertEq(networks[5], "flare");
        assertEq(networks[6], "hyperevm");
        assertEq(networks[7], "polygon");
        assertEq(networks[8], "robinhood");
    }

    /// Every release in the record was cut before `zerog` joined, so each is
    /// required only on the pre-`zerog` roster.
    function testEveryCurrentReleaseNarrowed() external pure {
        DeploySuite[] memory released = narrowReleasedNetworks(LibReleasedSuites.releasedSuites());
        assertGt(released.length, 0);
        for (uint256 i = 0; i < released.length; i++) {
            assertPreZerogRoster(released[i].networks);
        }
    }

    function testReleasedBeforeZerogBoundary() external pure {
        assertTrue(releasedBeforeZerog("decimal-float@0_1_1"));
        assertTrue(releasedBeforeZerog("log-tables@0_1_3"));
        assertTrue(releasedBeforeZerog("decimal-float@0_1_13"));
        assertFalse(releasedBeforeZerog("decimal-float@0_1_14"));
        assertFalse(releasedBeforeZerog("decimal-float@0_2_0"));
        assertFalse(releasedBeforeZerog("decimal-float@1_0_0"));
    }

    function testReleasedBeforeZerogNoTag() external pure {
        assertFalse(releasedBeforeZerog("decimal-float"));
    }

    function testReleasedBeforeZerogRefusesNonTag() external {
        vm.expectRevert(abi.encodeWithSelector(UnreleasableVersion.selector, "candidate"));
        this.externalReleasedBeforeZerog("decimal-float@candidate");
    }

    /// A release after the cutoff keeps the declaration's networks.
    function testReleaseAfterZerogNotNarrowed() external pure {
        DeploySuite[] memory released = new DeploySuite[](1);
        released[0].suite = "decimal-float@0_1_14";
        released = narrowReleasedNetworks(released);
        assertEq(released[0].networks.length, 0);
    }
}
