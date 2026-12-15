// SPDX-License-Identifier: LicenseRef-DCL-1.0
// SPDX-FileCopyrightText: Copyright (c) 2020 Rain Open Source Software Ltd
pragma solidity ^0.8.25;

import {DeploySuite} from "rain-deploy-0.1.61/src/abstract/RainDeploySuitesBase.sol";

library LibReleasedSuites {
    function releasedSuites(string[] memory) internal pure returns (DeploySuite[] memory) {
        return new DeploySuite[](0);
    }
}
