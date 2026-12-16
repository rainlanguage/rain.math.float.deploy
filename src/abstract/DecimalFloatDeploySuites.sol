// SPDX-License-Identifier: LicenseRef-DCL-1.0
// SPDX-FileCopyrightText: Copyright (c) 2020 Rain Open Source Software Ltd
pragma solidity ^0.8.25;

import {DeployDeclaration, DeploySuite, NetworkDependency, RainDeploySuitesBase} from "./RainDeploySuitesBase.sol";
import {LibLazyBytes} from "rain-deploy-0.1.61/src/lib/LibLazyBytes.sol";
import {LibRainDeployDeclaration} from "rain-deploy-0.1.61/src/lib/LibRainDeployDeclaration.sol";
import {LibRainDeployZoltuMechanism} from "rain-deploy-0.1.61/src/lib/LibRainDeployZoltuMechanism.sol";
import {LibReleasedSuites} from "../generated/LibReleasedSuites.sol";

/// @title DecimalFloatDeploySuites
/// @notice Everything this repo deploys, declared ONCE: the released suites
/// read from the generated `LibReleasedSuites`, which `script/Build.sol` emits
/// from the frozen record. `script/Build.sol` declares the `decimal-float`
/// contract it snapshots.
///
/// The released side includes the released `log-tables` suites frozen by the
/// releases that shipped them. No new release declares log tables: the current
/// `rain-math-float` computes logarithms without them, so a new release
/// freezes `DecimalFloat` alone.
///
/// It lives in `src/` rather than `test/` because `.soldeerignore` excludes
/// `test/` from the published package, and in a deploy repo the deployment
/// process is the product.
abstract contract DecimalFloatDeploySuites is RainDeploySuitesBase {
    /// The suite key every `DecimalFloat` release is cut under.
    string constant DECIMAL_FLOAT_SUITE = "decimal-float";

    /// The artifact every `DecimalFloat` release is compiled from.
    string constant DECIMAL_FLOAT_ARTIFACT_PATH = "src/concrete/DecimalFloat.sol:DecimalFloat";

    /// @inheritdoc RainDeploySuitesBase
    function declaration() internal view override returns (DeployDeclaration memory) {
        DeployDeclaration memory declared;
        LibRainDeployDeclaration.extend(declared);
        LibRainDeployZoltuMechanism.extend(declared);
        LibRainDeployDeclaration.addReleased(
            declared, LibReleasedSuites.releasedSuites(LibRainDeployDeclaration.everyNetwork(declared))
        );
        return declared;
    }

    /// The template the released `log-tables` entries take their key and
    /// artifact path from. Those releases were cut while this repo still
    /// generated the tables; their address, code and dependencies are read from
    /// each release's frozen `src/generated/<tag>/LogTables.sol`, and only the
    /// key and artifact path come from here. The artifact path is the one
    /// those releases were cut with: the tables were a data contract that no
    /// compiler produces, so no current source anchors them.
    /// @return The template.
    function releasedLogTablesTemplate() internal pure returns (DeploySuite memory) {
        return DeploySuite({
            suite: "log-tables",
            creationCode: LibLazyBytes.empty(),
            storedDeployedAddress: address(0),
            storedBytecodeHash: bytes32(0),
            storedRuntimeCode: LibLazyBytes.empty(),
            artifactPath: "src/generated/LogTables.bytes.sol:LogTables",
            dependencies: LibLazyBytes.inlined(new NetworkDependency[](0)),
            mechanismData: LibLazyBytes.inlined(LibRainDeployZoltuMechanism.mechanismData()),
            networks: new string[](0),
            describedByMeta: LibLazyBytes.empty()
        });
    }
}
