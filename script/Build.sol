// SPDX-License-Identifier: LicenseRef-DCL-1.0
// SPDX-FileCopyrightText: Copyright (c) 2020 Rain Open Source Software Ltd
pragma solidity =0.8.25;

import {BuildScript, GeneratedContract, RetiredContract} from "rain-deploy-0.1.61/src/abstract/BuildScript.sol";
import {LibRainDeploySnapshot} from "rain-deploy-0.1.61/src/lib/LibRainDeploySnapshot.sol";
import {LibRainDeployZoltuMechanism} from "rain-deploy-0.1.61/src/lib/LibRainDeployZoltuMechanism.sol";
import {DeployDeclaration, NetworkDependency} from "../src/abstract/RainDeploySuitesBase.sol";
import {DecimalFloatDeploySuites} from "../src/abstract/DecimalFloatDeploySuites.sol";

contract Build is BuildScript, DecimalFloatDeploySuites {
    function generatedContracts(DeployDeclaration memory) internal pure override returns (GeneratedContract[] memory) {
        GeneratedContract[] memory contracts = new GeneratedContract[](1);
        contracts[0] = GeneratedContract({
            contractName: "DecimalFloat",
            constantPrefix: "",
            suite: DECIMAL_FLOAT_SUITE,
            artifactPath: DECIMAL_FLOAT_ARTIFACT_PATH,
            dependencies: new NetworkDependency[](0),
            mechanismData: LibRainDeployZoltuMechanism.mechanismData(),
            unanchorableReason: ""
        });
        return contracts;
    }

    function retiredContracts() internal pure override returns (RetiredContract[] memory) {
        RetiredContract[] memory retired = new RetiredContract[](1);
        retired[0] = RetiredContract({contractName: "LogTables", template: releasedLogTablesTemplate()});
        return retired;
    }

    function regenerateSnapshots() internal override {
        GeneratedContract[] memory contracts = checkedGeneratedContracts(declaration());
        for (uint256 i = 0; i < contracts.length; i++) {
            LibRainDeploySnapshot.writeSnapshot(
                vm,
                recordRoot(),
                LibRainDeploySnapshot.CANDIDATE,
                contracts[i].contractName,
                vm.getCode(contracts[i].artifactPath),
                contracts[i].dependencies
            );
        }
    }
}
